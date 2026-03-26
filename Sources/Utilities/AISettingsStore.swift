import Foundation
import Combine

final class AISettingsStore: ObservableObject {
    static let shared = AISettingsStore()

    private let key = "reader.ai.settings.v1"

    struct Settings: Codable {
        var enabledCustom: Bool = false
        var baseURL: String = "https://api.openai.com/v1/chat/completions"
        var headersJSON: String = """
{"Authorization": "Bearer YOUR_API_KEY", "Content-Type": "application/json"}
"""
        var requestTemplate: String = """
{"model": "{model}", "messages": [{"role":"system","content":"You are a concise translator. Only return the translation."},{"role":"user","content":"Translate to {target}: {text}"}], "temperature":0.2}
"""
        var responsePath: String = "choices.0.message.content"
        var modelName: String = "gpt-3.5-turbo"
    }

    @Published var settings: Settings

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let s = try? JSONDecoder().decode(Settings.self, from: data) {
            settings = s
        } else {
            settings = Settings()
            persist()
        }
    }

    func persist() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
