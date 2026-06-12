import AVFoundation

// wraps AVSpeechSynthesizer to read Spanish text out loud with the right regional accent
class SpeechService {

    static let shared = SpeechService()
    private let synthesizer = AVSpeechSynthesizer()

    // maps each dialect to the correct BCP-47 locale code
    private let localeMap: [String: String] = [
        "Mexico":    "es-MX",
        "Spain":     "es-ES",
        "Argentina": "es-AR",
        "Colombia":  "es-CO",
        "General":   "es-419"
    ]

    func speak(_ text: String, dialect: String) {
        // stop anything currently playing before starting a new one
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        let localeID = localeMap[dialect] ?? "es-MX"
        utterance.voice = AVSpeechSynthesisVoice(language: localeID)
        utterance.rate = 0.45 // slightly slower than default so its easier to follow
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    var isSpeaking: Bool {
        synthesizer.isSpeaking
    }
}
