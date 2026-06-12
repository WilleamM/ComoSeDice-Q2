import Foundation
import SwiftUI
import Combine

@MainActor
class TranslateViewModel: ObservableObject {

    @Published var sourceText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // dialect selection - defaults to Mexico
    @Published var selectedDialect: String = "Mexico"

    // holds the most recent translation result
    @Published var currentResult: TranslationResult?

    // history of all translations - loaded from disk on launch
    @Published var history: [TranslationResult] = History.load()

    let translator = GPTTranslator()

    // toggles the favorite state of a history item and saves to disk
    func toggleFavorite(id: UUID) {
        if let index = history.firstIndex(where: { $0.id == id }) {
            history[index].isFavorited.toggle()
            History.save(history)
        }
    }

    func translate() async {
        let text = sourceText.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return }

        isLoading = true
        errorMessage = nil
        currentResult = nil

        do {
            // one API call now gets us everything
            let response = try await translator.translate(text, dialect: selectedDialect)

            let result = TranslationResult(
                originalText: text,
                standardTranslation: response.standard,
                slangVariations: response.slang_variations,
                tone: response.tone,
                explanation: response.explanation,
                usageExample: response.usage_example,
                usageExampleEnglish: response.usage_example_english,
                dialect: selectedDialect,
                date: Date()
            )

            currentResult = result
            history.insert(result, at: 0) // newest first
            History.save(history) // persist to disk so it survives app restarts

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
