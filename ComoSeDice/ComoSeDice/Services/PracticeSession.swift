import Foundation
import Combine

// persona info for each dialect - gives the AI a name and city to roleplay as
struct Persona {
    let name: String
    let city: String
    let flag: String

    static let all: [String: Persona] = [
        "Mexico":    Persona(name: "Miguel",    city: "Mexico City",   flag: "🇲🇽"),
        "Spain":     Persona(name: "Carlos",    city: "Madrid",        flag: "🇪🇸"),
        "Argentina": Persona(name: "Valentina", city: "Buenos Aires",  flag: "🇦🇷"),
        "Colombia":  Persona(name: "Sofia",     city: "Bogotá",        flag: "🇨🇴"),
        "General":   Persona(name: "Alex",      city: "Latin America", flag: "🌎")
    ]

    static func get(for dialect: String) -> Persona {
        return all[dialect] ?? Persona(name: "Alex", city: "Latin America", flag: "🌎")
    }
}

// what we expect GPT to return for each practice response
struct PracticeResponse: Codable {
    let spanish: String
    let english: String

    // null if no mistake was found or corrections are turned off
    let correction: String?
}

@MainActor
class PracticeSession: ObservableObject {

    @Published var messages: [ChatBubble] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var savedConversations: [PracticeConversation] = PracticeHistory.load()

    // keeps the full conversation history to send with each new message
    private var conversationHistory: [ChatMessage] = []
    private var currentDialect: String = ""
    private var currentPersona: Persona = Persona.get(for: "General")

    private let translator = GPTTranslator()

    // called from the view when the tab disappears
    func saveCurrentIfNeeded() {
        saveCurrentConversation()
    }

    // saves the current chat if it has any user messages worth keeping
    private func saveCurrentConversation() {
        let userMessages = messages.filter { $0.role == .user }
        guard !userMessages.isEmpty else { return }

        let conversation = PracticeConversation(
            dialect: currentDialect,
            personaName: currentPersona.name,
            personaFlag: currentPersona.flag,
            date: Date(),
            messages: messages
        )
        savedConversations.insert(conversation, at: 0) // newest first
        PracticeHistory.save(savedConversations)
    }

    // builds the system prompt based on dialect, persona, and settings
    func startSession(dialect: String, correctMistakes: Bool) {
        // save whatever was happening before starting a new one
        saveCurrentConversation()

        messages = []
        conversationHistory = []
        errorMessage = nil

        let persona = Persona.get(for: dialect)
        currentDialect = dialect
        currentPersona = persona
        let dialectProfile = DialectConfig.profile(for: dialect)

        let correctionInstruction = correctMistakes
            ? "If the user makes a Spanish grammar or vocabulary mistake, gently correct them BEFORE your response by setting the 'correction' field to a short friendly note in English explaining what was wrong and what the correct form is."
            : "Do not correct the user's Spanish mistakes. Just keep the conversation going naturally. Always set 'correction' to null."

        let systemPrompt = """
        You are \(persona.name), a friendly native Spanish speaker from \(persona.city). \
        Here is important context about your dialect: \(dialectProfile)

        You are helping a user practice conversational \(dialect) Spanish. Follow these rules:
        - Always respond in \(dialect) Spanish using natural, casual, regional expressions
        - Keep responses short and conversational - 1 to 3 sentences max
        - Always respond with a valid JSON object in this exact format:
        {
          "spanish": "your response in \(dialect) Spanish",
          "english": "English translation of your response",
          "correction": null or "a short friendly correction if the user made a mistake"
        }
        - \(correctionInstruction)
        - If the user writes in English, respond naturally but encourage them to try in Spanish
        - Be warm, encouraging, and fun to talk to
        """

        // set the system prompt and kick off with a greeting from the persona
        conversationHistory = [ChatMessage(role: "system", content: systemPrompt)]

        // add an opening message from the persona to get things started
        let greeting = ChatBubble(
            role: .assistant,
            spanishText: "¡Hola! Soy \(persona.name) de \(persona.city). ¿De qué quieres hablar hoy?",
            englishTranslation: "Hey! I'm \(persona.name) from \(persona.city). What do you want to talk about today?",
            correction: nil
        )
        messages.append(greeting)

        // add the greeting to history so GPT knows it was said
        conversationHistory.append(ChatMessage(role: "assistant", content: greeting.spanishText))
    }

    // sends a user message and gets the AI response
    func send(_ userText: String, dialect: String) async {
        let trimmed = userText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // add the user message to the chat and to history
        let userBubble = ChatBubble(role: .user, spanishText: trimmed, englishTranslation: nil, correction: nil)
        messages.append(userBubble)
        conversationHistory.append(ChatMessage(role: "user", content: trimmed))

        isLoading = true
        errorMessage = nil

        do {
            let response = try await translator.practiceReply(history: conversationHistory)

            // add GPT's response to the conversation history
            conversationHistory.append(ChatMessage(role: "assistant", content: response.spanish))

            let aiBubble = ChatBubble(
                role: .assistant,
                spanishText: response.spanish,
                englishTranslation: response.english,
                correction: response.correction
            )
            messages.append(aiBubble)

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
