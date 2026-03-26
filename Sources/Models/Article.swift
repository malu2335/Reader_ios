import Foundation

struct Article: Identifiable, Codable, Equatable {
    let id: UUID
    let title: String
    let author: String
    let excerpt: String
    let content: String
    let publishedAt: Date
    let imageURL: URL?

    init(id: UUID = .init(), title: String, author: String, excerpt: String, content: String, publishedAt: Date = Date(), imageURL: URL? = nil) {
        self.id = id
        self.title = title
        self.author = author
        self.excerpt = excerpt
        self.content = content
        self.publishedAt = publishedAt
        self.imageURL = imageURL
    }
}
