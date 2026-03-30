import SwiftUI
import SwiftData

struct ArticleListView: View {
    @Query(sort: \SavedArticle.dateAdded, order: .reverse) private var articles: [SavedArticle]
    @Environment(\.modelContext) private var modelContext
    @State private var selection: Set<PersistentIdentifier> = []
    @State private var isSelecting = false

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
                    List(selection: $selection) {
                        ForEach(articles) { article in
                            NavigationLink(value: article) {
                                ArticleRow(article: article)
                            }
                            .tag(article.persistentModelID)
                        }
                        .onDelete(perform: isSelecting ? nil : deleteArticles)
                    }
                    .environment(\.editMode, .constant(isSelecting ? .active : .inactive))
                }
            }
            .navigationTitle("Articles")
            .navigationDestination(for: SavedArticle.self) { article in
                ArticleDetailView(article: article)
            }
            .toolbar {
                if !articles.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(isSelecting ? "Done" : "Select") {
                            if isSelecting {
                                selection.removeAll()
                            }
                            isSelecting.toggle()
                        }
                    }

                    if isSelecting {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Select All") {
                                if selection.count == articles.count {
                                    selection.removeAll()
                                } else {
                                    selection = Set(articles.map(\.persistentModelID))
                                }
                            }
                        }

                        ToolbarItem(placement: .bottomBar) {
                            Button(role: .destructive) {
                                deleteSelected()
                            } label: {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Delete \(selection.count) article\(selection.count == 1 ? "" : "s")")
                                }
                            }
                            .disabled(selection.isEmpty)
                        }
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

    private func deleteSelected() {
        for article in articles where selection.contains(article.persistentModelID) {
            modelContext.delete(article)
        }
        try? modelContext.save()
        selection.removeAll()
        isSelecting = false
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
