import SwiftUI

struct TranslateView: View {

    @EnvironmentObject var viewModel: TranslateViewModel
    @EnvironmentObject var settings: AppSettings

    // controls keyboard focus so we can dismiss it
    @FocusState private var inputFocused: Bool

    // tracks which card just got copied so we can show "copied!" briefly
    @State private var copiedCard: String? = nil

    // char limit for the input
    let charLimit = 200

    var body: some View {

        ScrollView {
            VStack(spacing: 16) {

                // header
                ZStack {
                    polyGreen.ignoresSafeArea(edges: .top)
                    VStack(spacing: 4) {
                        Text("Translate")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(viewModel.selectedDialect) Spanish")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 56)
                    .padding(.bottom, 20)
                }

                // input card
                VStack(alignment: .leading, spacing: 8) {
                    Text("English")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .textCase(.uppercase)

                    TextEditor(text: $viewModel.sourceText)
                        .frame(height: 100)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .focused($inputFocused)
                        // enforce the char limit
                        .onChange(of: viewModel.sourceText) { _, newValue in
                            if newValue.count > charLimit {
                                viewModel.sourceText = String(newValue.prefix(charLimit))
                            }
                        }

                    // character counter - turns red near the limit
                    HStack {
                        Spacer()
                        Text("\(viewModel.sourceText.count)/\(charLimit)")
                            .font(.caption)
                            .foregroundColor(viewModel.sourceText.count > 180 ? .red : .gray)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(14)
                .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
                .padding(.horizontal)
                // tap anywhere outside the editor to dismiss keyboard
                .onTapGesture { inputFocused = false }

                // translate button
                Button(action: {
                    inputFocused = false
                    Task { await viewModel.translate() }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("Translate")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(viewModel.sourceText.isEmpty ? Color.gray.opacity(0.4) : polyGreen)
                .foregroundColor(.white)
                .cornerRadius(12)
                .padding(.horizontal)
                .disabled(viewModel.isLoading || viewModel.sourceText.isEmpty)

                // error message
                if let error = viewModel.errorMessage {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .font(.footnote)
                        .padding(.horizontal)
                }

                // results - only shows once we have something
                if let result = viewModel.currentResult {

                    // favorite + share buttons row
                    HStack(spacing: 20) {

                        // favorite button
                        Button(action: {
                            viewModel.toggleFavorite(id: result.id)
                            // update currentResult to reflect the new favorite state
                            if let updated = viewModel.history.first(where: { $0.id == result.id }) {
                                viewModel.currentResult = updated
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: result.isFavorited ? "star.fill" : "star")
                                    .foregroundColor(result.isFavorited ? .orange : .gray)
                                Text(result.isFavorited ? "Saved" : "Save")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()

                        // share button - formats the translation as readable text
                        ShareLink(item: shareText(result)) {
                            HStack(spacing: 6) {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share")
                                    .font(.subheadline)
                            }
                            .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal, 24)

                    // standard translation card
                    ResultCard(title: "Standard Spanish", copyText: result.standardTranslation, copiedCard: $copiedCard, speakText: result.standardTranslation, dialect: result.dialect) {
                        Text(result.standardTranslation)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // tone badge card - only shows if enabled in settings
                    if settings.showTone {
                        ResultCard(title: "Tone", copyText: result.tone, copiedCard: $copiedCard) {
                            Text(result.tone)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(toneColor(result.tone).opacity(0.15))
                                .foregroundColor(toneColor(result.tone))
                                .cornerRadius(20)
                        }
                    }

                    // slang variations card - only shows if enabled in settings
                    if settings.showSlangVariations {
                        ResultCard(title: "How Locals Say It", copyText: result.slangVariations.joined(separator: "\n"), copiedCard: $copiedCard) {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(result.slangVariations, id: \.self) { variation in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle()
                                            .fill(polyGreen)
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 6)
                                        Text(variation)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }
                        }
                    }

                    // usage in a sentence card - only shows if enabled in settings
                    if settings.showUsageExample {
                        ResultCard(title: "Used in a Sentence", copyText: result.usageExample, copiedCard: $copiedCard, speakText: result.usageExample, dialect: result.dialect) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(result.usageExample)
                                    .italic()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(result.usageExampleEnglish)
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }

                    // explain this phrase card - only shows if enabled in settings
                    if settings.showExplanation {
                        ResultCard(title: "Explain This Phrase", copyText: result.explanation, copiedCard: $copiedCard) {
                            Text(result.explanation)
                                .font(.subheadline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }

                Spacer(minLength: 30)
            }
        }
        .ignoresSafeArea(edges: .top)
        // done button above keyboard
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { inputFocused = false }
                    .foregroundColor(polyGreen)
            }
        }
    }

    // color codes the tone badge
    func toneColor(_ tone: String) -> Color {
        switch tone.lowercased() {
        case "formal": return .blue
        case "casual": return polyGreen
        case "slang": return .orange
        default: return .gray
        }
    }

    // formats the full translation as a shareable string
    func shareText(_ result: TranslationResult) -> String {
        var text = "¿Cómo se dice? — \(result.dialect) Spanish\n\n"
        text += "English: \(result.originalText)\n"
        text += "Standard: \(result.standardTranslation)\n"
        text += "How locals say it: \(result.slangVariations.joined(separator: ", "))\n"
        if !result.usageExample.isEmpty {
            text += "Example: \(result.usageExample)"
        }
        return text
    }
}

// reusable card with copy and optional speak buttons in the top right
struct ResultCard<Content: View>: View {
    let title: String
    let copyText: String
    @Binding var copiedCard: String?

    // if a dialect is passed in the card gets a speaker button
    var speakText: String? = nil
    var dialect: String? = nil

    let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .textCase(.uppercase)

                Spacer()

                // speaker button - only shows on cards that have spanish text
                if let text = speakText, let dialect = dialect {
                    Button(action: {
                        SpeechService.shared.speak(text, dialect: dialect)
                    }) {
                        Image(systemName: "speaker.wave.2")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.trailing, 6)
                }

                // copy button - shows "Copied!" briefly after tapping
                Button(action: {
                    UIPasteboard.general.string = copyText
                    copiedCard = title
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedCard = nil
                    }
                }) {
                    Text(copiedCard == title ? "Copied!" : "Copy")
                        .font(.caption)
                        .foregroundColor(copiedCard == title ? polyGreen : .gray)
                }
            }

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
        .padding(.horizontal)
    }
}

#Preview {
    TranslateView()
        .environmentObject(TranslateViewModel())
        .environmentObject(AppSettings())
}
