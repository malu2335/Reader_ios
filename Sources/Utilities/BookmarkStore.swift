import Foundation

final class BookmarkStore {
    static let shared = BookmarkStore()
    private let key = "reader.bookmarks"
    private var set: Set<UUID> = []

    private init() {
        load()
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let ids = try? JSONDecoder().decode([UUID].self, from: data) {
            set = Set(ids)
        }
    }

    private func persist() {
        let ids = Array(set)
        if let data = try? JSONEncoder().encode(ids) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func isBookmarked(_ article: Article) -> Bool {
        set.contains(article.id)
    }

    func addBookmark(_ article: Article) {
        set.insert(article.id)
        persist()
    }

    func removeBookmark(_ article: Article) {
        set.remove(article.id)
        persist()
    }
}
