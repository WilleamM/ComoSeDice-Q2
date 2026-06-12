import Foundation

// stores a single translation result for history
struct TranslationResult: Identifiable, Codable {
    let id: UUID
    let originalText: String
    let standardTranslation: String

    // multiple slang variations instead of just one
    let slangVariations: [String]

    // tone of the translation (Formal, Casual, Slang)
    let tone: String

    // explains when/how a native speaker would actually use this
    let explanation: String

    // shows the phrase used in a real sentence
    let usageExample: String
    let usageExampleEnglish: String

    let dialect: String
    let date: Date

    // whether the user has starred this translation
    var isFavorited: Bool

    init(
        originalText: String,
        standardTranslation: String,
        slangVariations: [String],
        tone: String,
        explanation: String,
        usageExample: String,
        usageExampleEnglish: String,
        dialect: String,
        date: Date,
        isFavorited: Bool = false
    ) {
        self.id = UUID()
        self.originalText = originalText
        self.standardTranslation = standardTranslation
        self.slangVariations = slangVariations
        self.tone = tone
        self.explanation = explanation
        self.usageExample = usageExample
        self.usageExampleEnglish = usageExampleEnglish
        self.dialect = dialect
        self.date = date
        self.isFavorited = isFavorited
    }
}
