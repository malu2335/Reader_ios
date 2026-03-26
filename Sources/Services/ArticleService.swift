import Foundation

protocol ArticleService {
    /// 异步获取文章列表
    func fetchArticles() async throws -> [Article]
}
