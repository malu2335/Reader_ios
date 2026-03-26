import Foundation

protocol TranslationService {
    /// 将 text 翻译为目标语言 code（例如 "zh-CN", "en", "ja"）
    func translate(_ text: String, to targetLanguage: String) async throws -> String
}
