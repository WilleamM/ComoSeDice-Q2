import SwiftUI

struct PracticeView: View {

    @EnvironmentObject var viewModel: TranslateViewModel
    @EnvironmentObject var settings: AppSettings

    @StateObject private var session = PracticeSession()

    @State private var inputText = ""
    @State private var showHistory = false
    @FocusState private var inputFocused: Bool

    // get the persona for the current dialect so we can show name + flag in the header
    var persona: Persona {
        Persona.get(for: viewModel.selectedDialect)
    }

    var body: some View {

        VStack(spacing: 0) {

            // header with history button in the top right
            ZStack {
                polyGreen.ignoresSafeArea(edges: .top)

                VStack(spacing: 4) {
                    Text("Practice")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)
                    Text("\(persona.flag) \(persona.name) from \(persona.city)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(.top, 56)
                .padding(.bottom, 20)

                // history button in top right corner
                VStack {
                    HStack {
                        Spacer()
                        Button(action: { showHistory = true }) {
                            Image(systemName: "clock")
                                .foregroundColor(.white)
                                .padding(.trailing, 20)
                        }
                    }
                    Spacer()
                }
                .padding(.top, 60)
            }
            .frame(height: 130)

            // chat messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(session.messages) { bubble in
                            MessageBubbleView(bubble: bubble, dialect: viewModel.selectedDialect)
                                .id(bubble.id)
                        }

                        // loading indicator while waiting for GPT
                        if session.isLoading {
                            HStack {
                                ProgressView()
                                    .padding(12)
                                    .background(Color(.systemGray5))
                                    .cornerRadius(16)
                                Spacer()
                            }
                            .padding(.horizontal)
                        }

                        // error if something went wrong
                        if let error = session.errorMessage {
                            Text("Error: \(error)")
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 12)
                }
                // auto scroll to the latest message
                .onChange(of: session.messages.count) { _, _ in
                    if let last = session.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            Divider()

            // input bar + new conversation button
            VStack(spacing: 8) {

                // new conversation button
                Button(action: {
                    session.startSession(dialect: viewModel.selectedDialect, correctMistakes: settings.correctMistakes)
                }) {
                    Text("New Conversation")
                        .font(.caption)
                        .foregroundColor(polyGreen)
                }

                // text input + send button
                HStack(spacing: 10) {
                    TextField("Say something in Spanish...", text: $inputText, axis: .vertical)
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(20)
                        .focused($inputFocused)
                        .lineLimit(1...4)

                    // send button
                    Button(action: sendMessage) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : polyGreen)
                    }
                    .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || session.isLoading)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .padding(.top, 8)
            .background(Color(.systemBackground))
        }
        .ignoresSafeArea(edges: .top)
        // start a fresh session when the view first appears
        .onAppear {
            if session.messages.isEmpty {
                session.startSession(dialect: viewModel.selectedDialect, correctMistakes: settings.correctMistakes)
            }
        }
        // save current chat when the user leaves the tab
        .onDisappear {
            session.saveCurrentIfNeeded()
        }
        // restart if the dialect changes
        .onChange(of: viewModel.selectedDialect) { _, _ in
            session.startSession(dialect: viewModel.selectedDialect, correctMistakes: settings.correctMistakes)
        }
        // history sheet
        .sheet(isPresented: $showHistory) {
            PracticeHistoryView(session: session)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { inputFocused = false }
                    .foregroundColor(polyGreen)
            }
        }
    }

    func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""
        inputFocused = false
        Task {
            await session.send(text, dialect: viewModel.selectedDialect)
        }
    }
}

// individual chat bubble view
struct MessageBubbleView: View {

    let bubble: ChatBubble
    var dialect: String = "General"

    var isUser: Bool { bubble.role == .user }

    var body: some View {
        VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {

            // correction note - shows above the AI bubble in yellow if there was a mistake
            if let correction = bubble.correction, !correction.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text(correction)
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
                .frame(maxWidth: 280, alignment: .leading)
                .padding(.leading, 12)
            }

            HStack {
                if isUser { Spacer() }

                VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {

                    // main spanish text
                    Text(bubble.spanishText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(isUser ? polyGreen : Color(.systemGray5))
                        .foregroundColor(isUser ? .white : .primary)
                        .cornerRadius(18)

                    // speaker + english translation row for AI messages
                    if !isUser {
                        HStack(spacing: 8) {
                            // speaker button reads the spanish text out loud
                            Button(action: {
                                SpeechService.shared.speak(bubble.spanishText, dialect: dialect)
                            }) {
                                Image(systemName: "speaker.wave.2")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            if let translation = bubble.englishTranslation {
                                Text(translation)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.leading, 4)
                    }
                }
                .frame(maxWidth: 280, alignment: isUser ? .trailing : .leading)

                if !isUser { Spacer() }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    PracticeView()
        .environmentObject(TranslateViewModel())
        .environmentObject(AppSettings())
}
