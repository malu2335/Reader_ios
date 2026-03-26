import SwiftUI

struct ArticleListView: View {
    @StateObject var viewModel: ArticleListViewModel
    @EnvironmentObject var translationProvider: TranslationServiceProvider
    @EnvironmentObject var aiSettings: AISettingsStore

    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    ProgressView("加载中...")
                } else if let err = viewModel.errorMessage, viewModel.articles.isEmpty {
                    VStack {
                        Text("错误：\(err)")
                            .foregroundColor(.red)
                        Button("重试") { viewModel.refresh() }
                            .padding(.top, 8)
                    }
                } else {
                    List(viewModel.articles) { article in
                        NavigationLink(destination: ArticleDetailView(viewModel: ArticleDetailViewModel(article: article, translationService: translationProvider.currentService))) {
                            ArticleRow(article: article)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable { viewModel.refresh() }
                }
            }
            .navigationTitle("Reader")
            .toolbar {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape")
                }
            }
        }
    }
}
