import Foundation

// a full saved practice conversation
struct PracticeConversation: Identifiable, Codable {
    let id: UUID
    let dialect: String
    let personaName: String
    let personaFlag: String
    let date: Date
    let messages: [ChatBubble]

    // first user message used as a preview in the history list
    var preview: String {
        messages.first(where: { $0.role == .user })?.spanishText ?? "No messages"
    }

    init(dialect: String, personaName: String, personaFlag: String, date: Date, messages: [ChatBubble]) {
        self.id = UUID()
        self.dialect = dialect
        self.personaName = personaName
        self.personaFlag = personaFlag
        self.date = date
        self.messages = messages
    }
}
