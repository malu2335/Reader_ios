import Foundation
import SwiftUI

@MainActor
final class ArticleDetailViewModel: ObservableObject {
    @Published var article: Article
    @Published var isBookmarked: Bool

    @Published var selectedLanguage: String
    @Published var translatedText: String?
    @Published var isTranslating: Bool = false
    @Published var translationError: String?
    @Published var showingTranslated: Bool = false

    let availableLanguages: [(code: String, name: String)] = [
        ("zh-CN", "简体中文"),
        ("zh-TW", "繁體中文"),
        ("en", "English"),
        ("ja", "日本語"),
        ("ko", "한국어"),
        ("fr", "Français"),
        ("de", "Deutsch"),
        ("es", "Español")
    ]

    private let bookmarkStore: BookmarkStore = .shared
    private let translationService: TranslationService
    private let cache = TranslationCache.shared

    init(article: Article, translationService: TranslationService = MockTranslationService()) {
        self.article = article
        self.translationService = translationService
        self.isBookmarked = bookmarkStore.isBookmarked(article)
        self.selectedLanguage = "zh-CN"
        self.translatedText = cache.get(article.content, language: selectedLanguage)
        self.showingTranslated = self.translatedText != nil
    }

    func toggleBookmark() {
        if isBookmarked {
            bookmarkStore.removeBookmark(article)
        } else {
            bookmarkStore.addBookmark(article)
        }
        isBookmarked.toggle()
    }

    func translateContent() {
        Task { await translateContentAsync() }
    }

    private func translateContentAsync() async {
        translationError = nil
        let lang = selectedLanguage

        if let cached = cache.get(article.content, language: lang) {
            translatedText = cached
            showingTranslated = true
            return
        }

        isTranslating = true
        do {
            let result = try await translationService.translate(article.content, to: lang)
            translatedText = result
            cache.set(result, for: article.content, language: lang)
            showingTranslated = true
        } catch {
            translationError = error.localizedDescription
        }
        isTranslating = false
    }

    func clearTranslation() {
        translatedText = nil
        showingTranslated = false
    }
}
