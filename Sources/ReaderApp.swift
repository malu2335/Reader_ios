import SwiftUI

@main
struct ReaderApp: App {
    @StateObject private var provider = TranslationServiceProvider.shared
    @StateObject private var aiSettings = AISettingsStore.shared

    var body: some Scene {
        WindowGroup {
            NavigationView {
                ArticleListView(viewModel: ArticleListViewModel(service: MockArticleService()))
                    .environmentObject(provider)
                    .environmentObject(aiSettings)
            }
        }
    }
}
