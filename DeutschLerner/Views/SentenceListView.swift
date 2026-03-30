import SwiftUI
import SwiftData

struct SentenceListView: View {
    let sentencePairs: [SentencePair]

    @Query private var savedWords: [SavedWord]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                ForEach(sentencePairs) { pair in
                    VStack(alignment: .leading, spacing: 8) {
                        TappableGermanTextView(
                            sentence: pair.source,
                            sentenceTranslation: pair.translated
                        )

                        if !pair.translated.isEmpty {
                            Text(pair.translated)
                                .font(.callout)
                                .foregroundStyle(Theme.textSecondary)
                        } else {
                            Text("Translating...")
                                .font(.callout)
                                .foregroundStyle(Theme.textTertiary)
                                .italic()
                        }
                    }
                    .padding(.horizontal)

                    if pair.id != sentencePairs.last?.id {
                        Divider()
                            .overlay(Theme.separator)
                            .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Theme.bg)
    }

    var highlightedWordsInArticle: [String] {
        let allText = sentencePairs.map(\.source).joined(separator: " ").lowercased()
        return savedWords.filter { word in
            allText.contains(word.sourceWord.lowercased())
        }.map(\.sourceWord)
    }
}
