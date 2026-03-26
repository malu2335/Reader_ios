import Foundation
import SwiftUI

@MainActor
final class ArticleListViewModel: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service: ArticleService

    init(service: ArticleService) {
        self.service = service
        Task { await load() }
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let items = try await service.fetchArticles()
            self.articles = items
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func refresh() {
        Task { await load() }
    }
}
