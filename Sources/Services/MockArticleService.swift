import Foundation

struct MockArticleService: ArticleService {
    func fetchArticles() async throws -> [Article] {
        // 模拟网络延迟
        try await Task.sleep(nanoseconds: 300 * 1_000_000)
        return sampleArticles()
    }

    private func sampleArticles() -> [Article] {
        [
            Article(title: "SwiftUI 基础入门", author: "作者A", excerpt: "SwiftUI 是 Apple 的现代 UI 框架...", content: """
SwiftUI 是 Apple 推出的声明式 UI 框架。它使用可组合的视图和状态驱动更新，使开发更直观。
示例代码、布局和动画都更易于实现。
"""),
            Article(title: "异步编程与 async/await", author: "作者B", excerpt: "async/await 简化异步代码...", content: """
从 Swift 5.5 开始引入 async/await，使异步流程像同步代码一样可读。
使用 Task、TaskGroup、Structured Concurrency 等可以写出更安全的并发代码。
""")
        ]
    }
}
