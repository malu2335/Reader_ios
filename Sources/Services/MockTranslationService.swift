import Foundation

struct MockTranslationService: TranslationService {
    func translate(_ text: String, to targetLanguage: String) async throws -> String {
        // 模拟网络延迟
        try await Task.sleep(nanoseconds: 300 * 1_000_000)
        return "[\(targetLanguage) 翻译] " + text
    }
}
