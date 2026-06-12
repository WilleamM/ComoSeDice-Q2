import Foundation
import Combine

// stores all user preferences and persists them across app launches
final class AppSettings: ObservableObject {

    @Published var showTone: Bool {
        didSet { UserDefaults.standard.set(showTone, forKey: "showTone") }
    }

    @Published var showSlangVariations: Bool {
        didSet { UserDefaults.standard.set(showSlangVariations, forKey: "showSlangVariations") }
    }

    @Published var showUsageExample: Bool {
        didSet { UserDefaults.standard.set(showUsageExample, forKey: "showUsageExample") }
    }

    @Published var showExplanation: Bool {
        didSet { UserDefaults.standard.set(showExplanation, forKey: "showExplanation") }
    }

    // whether the practice mode AI should correct the user's spanish mistakes
    @Published var correctMistakes: Bool {
        didSet { UserDefaults.standard.set(correctMistakes, forKey: "correctMistakes") }
    }

    // load saved values on init, default everything to true if never set before
    init() {
        let defaults = UserDefaults.standard
        showTone           = defaults.object(forKey: "showTone")           as? Bool ?? true
        showSlangVariations = defaults.object(forKey: "showSlangVariations") as? Bool ?? true
        showUsageExample   = defaults.object(forKey: "showUsageExample")   as? Bool ?? true
        showExplanation    = defaults.object(forKey: "showExplanation")    as? Bool ?? true
        correctMistakes    = defaults.object(forKey: "correctMistakes")    as? Bool ?? true
    }
}
