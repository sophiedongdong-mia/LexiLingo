import SwiftUI
import SwiftData

struct ArticleListView: View {
    @Query(sort: \SavedArticle.dateAdded, order: .reverse) private var articles: [SavedArticle]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            Group {
                if articles.isEmpty {
                    ContentUnavailableView(
                        "No Saved Articles",
                        systemImage: "doc.text",
                        description: Text("Translated texts will automatically appear here.")
                    )
                } else {
                    List {
                        ForEach(articles) { article in
                            NavigationLink(value: article) {
                                ArticleRow(article: article)
                            }
                        }
                        .onDelete(perform: deleteArticles)
                    }
                }
            }
            .navigationTitle("Articles")
            .navigationDestination(for: SavedArticle.self) { article in
                ArticleDetailView(article: article)
            }
            .toolbar {
                if !articles.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
            }
        }
    }

    private func deleteArticles(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(articles[index])
        }
    }
}

private struct ArticleRow: View {
    let article: SavedArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(article.title)
                .font(.headline)
                .lineLimit(2)

            HStack(spacing: 8) {
                if let src = article.sourceLang, let tgt = article.targetLang {
                    Text("\(src.flag) → \(tgt.flag)")
                        .font(.caption)
                }

                Text(article.dateAdded, format: .dateTime.day().month(.abbreviated).year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
