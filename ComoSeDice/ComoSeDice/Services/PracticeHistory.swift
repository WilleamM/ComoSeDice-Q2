import Foundation

// saves and loads practice conversation history - same pattern as History.swift
struct PracticeHistory {

    private static let key = "practice_history"

    static func save(_ conversations: [PracticeConversation]) {
        if let encoded = try? JSONEncoder().encode(conversations) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    static func load() -> [PracticeConversation] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([PracticeConversation].self, from: data) else {
            return []
        }
        return decoded
    }
}
