import Foundation

// GPT API structs for sending/receiving messages
struct ChatMessage: Codable {
    let role: String
    let content: String
}

struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let temperature: Double?
    let response_format: ResponseFormat?
}

// tells GPT to return JSON so we can parse it easily
struct ResponseFormat: Codable {
    let type: String
}

struct ChatChoice: Codable {
    struct Message: Codable {
        let role: String
        let content: String
    }
    let index: Int
    let message: Message
}

struct ChatResponse: Codable {
    let id: String
    let choices: [ChatChoice]
}

// what we expect GPT to give us back as JSON
struct TranslationResponse: Codable {
    let standard: String
    let slang_variations: [String]
    let tone: String
    let explanation: String
    let usage_example: String
    let usage_example_english: String
}

enum GPTTranslatorError: Error, LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Missing OpenAI API key. Add it to Secrets.swift."
        case .invalidResponse:
            return "Invalid response from server."
        case .httpError(let code):
            return "Server returned HTTP status code: \(code)"
        }
    }
}

final class GPTTranslator {
    private let session: URLSession
    private let model: String

    init(session: URLSession = .shared, model: String = "gpt-4o-mini") {
        self.session = session
        self.model = model
    }

    private func apiKey() -> String? {
        let key = Secrets.openAIKey
        return key.isEmpty || key == "YOUR_API_KEY_HERE" ? nil : key
    }

    // sends the full conversation history and gets back a practice response
    func practiceReply(history: [ChatMessage]) async throws -> PracticeResponse {
        guard let key = apiKey() else {
            throw GPTTranslatorError.missingAPIKey
        }

        let request = ChatRequest(
            model: model,
            messages: history,
            temperature: 0.8, // a bit more creative for natural conversation
            response_format: ResponseFormat(type: "json_object")
        )

        var urlRequest = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.addValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await session.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else { throw GPTTranslatorError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw GPTTranslatorError.httpError(http.statusCode) }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content,
              let jsonData = content.data(using: .utf8) else {
            throw GPTTranslatorError.invalidResponse
        }

        return try JSONDecoder().decode(PracticeResponse.self, from: jsonData)
    }

    // a single call that gets everything at once, so the standard, slang, tone, explanation, and usage
    func translate(_ english: String, dialect: String) async throws -> TranslationResponse {
        guard let key = apiKey() else {
            throw GPTTranslatorError.missingAPIKey
        }

        // pull in the dialect profile so the prompt has real cultural context not just a region name
        let dialectProfile = DialectConfig.profile(for: dialect)

        // prompt engineered to return all the info we need in one structured JSON response
        let systemPrompt = """
        You are a Spanish language expert specializing in \(dialect) Spanish.
        Here is important context about this dialect: \(dialectProfile)
        A user will give you an English phrase. You must respond ONLY with a valid JSON object in this exact format:
        {
          "standard": "the standard \(dialect) Spanish translation",
          "slang_variations": ["slang variation 1", "slang variation 2", "slang variation 3"],
          "tone": "Formal OR Casual OR Slang",
          "explanation": "A short explanation of when and how a native \(dialect) speaker would actually use this phrase in real life. Include any cultural context.",
          "usage_example": "A full natural Spanish sentence using one of the slang variations",
          "usage_example_english": "The English translation of that example sentence"
        }
        The slang_variations should use vocabulary and expressions authentic to \(dialect) Spanish specifically. Give 2-3 variations. No extra text outside the JSON.
        """

        let request = ChatRequest(
            model: model,
            messages: [
                .init(role: "system", content: systemPrompt),
                .init(role: "user", content: english)
            ],
            temperature: 0.6,
            response_format: ResponseFormat(type: "json_object")
        )

        var urlRequest = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.addValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await session.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse else { throw GPTTranslatorError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw GPTTranslatorError.httpError(http.statusCode) }

        // pull the content string out of the chat response
        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content,
              let jsonData = content.data(using: .utf8) else {
            throw GPTTranslatorError.invalidResponse
        }

        // parse the JSON GPT returned into our struct
        let translationResponse = try JSONDecoder().decode(TranslationResponse.self, from: jsonData)
        return translationResponse
    }
}
