import SwiftUI
import SwiftData

struct ArticleListView: View {
    @Query(sort: \SavedArticle.dateAdded, order: .reverse) private var articles: [SavedArticle]
    @Environment(\.modelContext) private var modelContext
    @State private var selection: Set<PersistentIdentifier> = []
    @State private var isSelecting = false
    @State private var searchText = ""
    @State private var showDeleteConfirm = false

    private var filteredArticles: [SavedArticle] {
        if searchText.isEmpty {
            return articles
        }
        let query = searchText.lowercased()
        return articles.filter {
            $0.title.lowercased().contains(query) ||
            $0.sourceText.lowercased().contains(query) ||
            $0.translatedText.lowercased().contains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if articles.isEmpty {
                    ContentUnavailableView(
                        "No Saved Articles",
                        systemImage: "doc.text",
                        description: Text("Translated texts will automatically appear here.")
                    )
                    .foregroundStyle(Theme.textSecondary)
                } else {
                    VStack(spacing: 0) {
                        if isSelecting && !selection.isEmpty {
                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Delete \(selection.count) article\(selection.count == 1 ? "" : "s")")
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                            }
                            .background(Theme.danger.opacity(0.1))
                        }

                        List(selection: $selection) {
                            ForEach(filteredArticles) { article in
                                NavigationLink(value: article) {
                                    ArticleRow(article: article)
                                }
                                .tag(article.persistentModelID)
                                .listRowBackground(Theme.bgSecondary)
                            }
                            .onDelete(perform: isSelecting ? nil : deleteArticles)
                        }
                        .scrollContentBackground(.hidden)
                        .background(Theme.bg)
                        .environment(\.editMode, .constant(isSelecting ? .active : .inactive))
                    }
                }
            }
            .background(Theme.bg)
            .navigationTitle("Articles")
            .searchable(text: $searchText, prompt: "Search articles...")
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
                        .foregroundStyle(Theme.accent)
                    }

                    if isSelecting {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(selection.count == filteredArticles.count ? "Deselect All" : "Select All") {
                                if selection.count == filteredArticles.count {
                                    selection.removeAll()
                                } else {
                                    selection = Set(filteredArticles.map(\.persistentModelID))
                                }
                            }
                            .foregroundStyle(Theme.accent)
                        }
                    }
                }
            }
            .confirmationDialog(
                "Delete \(selection.count) article\(selection.count == 1 ? "" : "s")?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    deleteSelected()
                }
            }
        }
    }

    private func deleteArticles(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredArticles[index])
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
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(2)

            HStack(spacing: 8) {
                if let src = article.sourceLang, let tgt = article.targetLang {
                    Text("\(src.flag) → \(tgt.flag)")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }

                Text(article.dateAdded, format: .dateTime.day().month(.abbreviated).year())
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)

                if !article.highlightedWords.isEmpty {
                    HStack(spacing: 2) {
                        Image(systemName: "bookmark.fill")
                            .font(.caption2)
                        Text("\(article.highlightedWords.count)")
                            .font(.caption2)
                    }
                    .foregroundStyle(Theme.accent)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
