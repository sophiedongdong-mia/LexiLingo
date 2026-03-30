import SwiftUI
import SwiftData

struct WordListView: View {
    @Query(sort: \SavedWord.dateAdded, order: .reverse) private var words: [SavedWord]
    @Environment(\.modelContext) private var modelContext
    @State private var quizMode = false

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
                        // Flashcard shortcut section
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

                        // Word list section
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
        }
    }

    private func deleteWords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(words[index])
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
                Text(word.sourceWord)
                    .font(.headline)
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
