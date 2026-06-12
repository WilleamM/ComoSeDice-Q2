import Foundation

// handles saving and loading translation history so it survives app restarts
struct History {

    // key used to store the history array in userdefaults
    private static let key = "translation_history"

    // saves the full history array to phone disk
    static func save(_ history: [TranslationResult]) {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    // loads history from disk, returns empty array if nothing saved yet
    static func load() -> [TranslationResult] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([TranslationResult].self, from: data) else {
            return []
        }
        return decoded
    }
}
