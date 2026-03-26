import Foundation

struct OpenAITranslationService: TranslationService {
    let apiKey: String
    let model: String = "gpt-3.5-turbo"

    enum OpenAIError: Error {
        case missingAPIKey
        case invalidResponse
        case serverError(String)
    }

    func translate(_ text: String, to targetLanguage: String) async throws -> String {
        guard !apiKey.isEmpty else { throw OpenAIError.missingAPIKey }

        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // 提示：要求模型仅返回译文，不要返回多余的说明
        let system = "You are a concise translator. Only return the translated text, without extra commentary."
        let user = "Translate the following text to \(targetLanguage). Return only the translation.\n\n\(text)"

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": user]
            ],
            "temperature": 0.2
        ]

        req.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw OpenAIError.invalidResponse }

        if !(200...299).contains(http.statusCode) {
            let msg = String(data: data, encoding: .utf8) ?? "statusCode=\(http.statusCode)"
            throw OpenAIError.serverError(msg)
        }

        struct ChoiceMessage: Decodable {
            struct Choice: Decodable {
                struct Msg: Decodable { let content: String }
                let message: Msg
            }
            let choices: [Choice]
        }

        let decoded = try JSONDecoder().decode(ChoiceMessage.self, from: data)
        guard let first = decoded.choices.first else { throw OpenAIError.invalidResponse }
        return first.message.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
