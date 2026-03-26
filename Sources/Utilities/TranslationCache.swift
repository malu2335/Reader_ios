import Foundation

final class TranslationCache {
    static let shared = TranslationCache()
    private let key = "reader.translation.cache.v1"
    private var dict: [String: String] = [:]
    private init() { load() }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            dict = decoded
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func cacheKey(for text: String, language: String) -> String {
        let hash = String(text.hashValue)
        return "\(hash)::\(language)"
    }

    func get(_ text: String, language: String) -> String? {
        dict[cacheKey(for: text, language: language)]
    }

    func set(_ translated: String, for text: String, language: String) {
        dict[cacheKey(for: text, language: language)] = translated
        persist()
    }
}
