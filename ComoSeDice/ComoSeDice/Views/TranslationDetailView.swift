import SwiftUI

// full detail view for a history item - pushed from the history tab
struct TranslationDetailView: View {

    @EnvironmentObject var viewModel: TranslateViewModel
    @EnvironmentObject var settings: AppSettings

    let result: TranslationResult

    // tracks which card just got copied
    @State private var copiedCard: String? = nil

    // grab the live version from history so the favorite state stays in sync
    var liveResult: TranslationResult {
        viewModel.history.first(where: { $0.id == result.id }) ?? result
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // dialect + date header info
                HStack {
                    Text(liveResult.dialect + " Spanish")
                        .font(.subheadline)
                        .foregroundColor(polyGreen)
                    Spacer()
                    Text(liveResult.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)
                .padding(.top, 12)

                // standard translation
                ResultCard(title: "Standard Spanish", copyText: liveResult.standardTranslation, copiedCard: $copiedCard, speakText: liveResult.standardTranslation, dialect: liveResult.dialect) {
                    Text(liveResult.standardTranslation)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // tone
                ResultCard(title: "Tone", copyText: liveResult.tone, copiedCard: $copiedCard) {
                    Text(liveResult.tone)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(toneColor(liveResult.tone).opacity(0.15))
                        .foregroundColor(toneColor(liveResult.tone))
                        .cornerRadius(20)
                }

                // slang variations
                ResultCard(title: "How Locals Say It", copyText: liveResult.slangVariations.joined(separator: "\n"), copiedCard: $copiedCard) {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(liveResult.slangVariations, id: \.self) { variation in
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

                // usage example
                ResultCard(title: "Used in a Sentence", copyText: liveResult.usageExample, copiedCard: $copiedCard, speakText: liveResult.usageExample, dialect: liveResult.dialect) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(liveResult.usageExample)
                            .italic()
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(liveResult.usageExampleEnglish)
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                // explanation
                ResultCard(title: "Explain This Phrase", copyText: liveResult.explanation, copiedCard: $copiedCard) {
                    Text(liveResult.explanation)
                        .font(.subheadline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Spacer(minLength: 30)
            }
        }
        .navigationTitle(liveResult.originalText)
        .navigationBarTitleDisplayMode(.inline)
        // favorite button in the nav bar
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    viewModel.toggleFavorite(id: liveResult.id)
                }) {
                    Image(systemName: liveResult.isFavorited ? "star.fill" : "star")
                        .foregroundColor(liveResult.isFavorited ? .orange : .gray)
                }
            }
        }
    }

    func toneColor(_ tone: String) -> Color {
        switch tone.lowercased() {
        case "formal": return .blue
        case "casual": return polyGreen
        case "slang": return .orange
        default: return .gray
        }
    }
}
