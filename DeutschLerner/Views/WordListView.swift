import SwiftUI
import SwiftData
import Translation

struct WordListView: View {
    @Query(sort: \SavedWord.dateAdded, order: .reverse) private var words: [SavedWord]
    @Environment(\.modelContext) private var modelContext
    @State private var quizMode = false
    @State private var articleLookupConfig: TranslationSession.Configuration?
    @State private var wordsNeedingArticles: [SavedWord] = []

    var body: some View {
        NavigationStack {
            Group {
                if words.isEmpty {
                    ContentUnavailableView(
                        "No Saved Words",
                        systemImage: "text.book.closed",
                        description: Text("Tap words in translated text to save them here.")
                    )
                } else {
                    List {
                        Section {
                            NavigationLink {
                                FlashCardPickerView()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "rectangle.on.rectangle.angled")
                                        .font(.title2)
                                        .foregroundStyle(.blue)
                                        .frame(width: 36)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Flashcards")
                                            .font(.headline)
                                        Text("\(words.count) words available")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }

                        Section("Saved Words") {
                            ForEach(words) { word in
                                NavigationLink(value: word) {
                                    WordRow(word: word, quizMode: quizMode)
                                }
                            }
                            .onDelete(perform: deleteWords)
                        }
                    }
                }
            }
            .navigationTitle("Word List")
            .navigationDestination(for: SavedWord.self) { word in
                WordDetailView(word: word)
            }
            .toolbar {
                if !words.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(quizMode ? "Show All" : "Quiz Mode") {
                            quizMode.toggle()
                        }
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .opacity(words.isEmpty ? 0 : 1)
                }
            }
            .onAppear {
                lookUpMissingArticles()
            }
            .translationTask(articleLookupConfig) { session in
                await fetchArticles(session: session)
            }
        }
    }

    private func deleteWords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(words[index])
        }
    }

    /// Find German nouns that don't have an article yet and trigger lookup
    private func lookUpMissingArticles() {
        wordsNeedingArticles = words.filter {
            $0.sourceLanguage == "de" && $0.isNoun && $0.article == nil
        }
        guard !wordsNeedingArticles.isEmpty else { return }

        // Trigger a reverse translation (EN → DE) to get articles
        articleLookupConfig = .init(
            source: Locale.Language(identifier: "en"),
            target: Locale.Language(identifier: "de")
        )
    }

    /// Translate "the [english word]" from EN→DE to extract the German article
    private func fetchArticles(session: TranslationSession) async {
        let batch = wordsNeedingArticles
        guard !batch.isEmpty else { return }

        do {
            let requests = batch.enumerated().map { index, word in
                // Translate "the [english]" → should give "der/die/das [German]"
                TranslationSession.Request(
                    sourceText: "the \(word.translatedWord)",
                    clientIdentifier: "\(index)"
                )
            }

            let responses = try await session.translations(from: requests)
            for response in responses {
                guard let idStr = response.clientIdentifier,
                      let index = Int(idStr),
                      index < batch.count else { continue }

                let word = batch[index]
                let translated = response.targetText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

                // Extract the article from the response
                let germanArticles = ["der", "die", "das"]
                for art in germanArticles {
                    if translated.hasPrefix(art + " ") {
                        word.article = art
                        break
                    }
                }
            }
            try? modelContext.save()
        } catch {
            print("[LinguaLens] Article lookup failed: \(error)")
        }
    }
}

private struct WordRow: View {
    let word: SavedWord
    let quizMode: Bool
    @State private var revealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if let lang = word.sourceLang {
                    Text(lang.flag)
                }

                Text(word.displayForm)
                    .font(.headline)
            }

            // Show form label (noun/verb info)
            if let label = word.formLabel {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.blue)
                    .italic()
            }

            if quizMode && !revealed {
                Button("Tap to reveal") {
                    revealed = true
                }
                .font(.subheadline)
                .foregroundStyle(.blue)
            } else {
                HStack(spacing: 6) {
                    if let lang = word.targetLang {
                        Text(lang.flag)
                    }
                    Text(word.translatedWord)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
        .onChange(of: quizMode) {
            revealed = false
        }
    }
}
