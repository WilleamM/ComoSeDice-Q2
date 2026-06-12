import Foundation

// represents a single message in the practice conversation
struct ChatBubble: Identifiable, Codable {
    let id: UUID
    let role: Role
    let spanishText: String

    // english translation shown below the spanish - only on AI messages
    let englishTranslation: String?

    // if GPT spotted a mistake, the correction goes here
    let correction: String?

    enum Role: String, Codable {
        case user
        case assistant
    }

    init(role: Role, spanishText: String, englishTranslation: String?, correction: String?) {
        self.id = UUID()
        self.role = role
        self.spanishText = spanishText
        self.englishTranslation = englishTranslation
        self.correction = correction
    }
}
