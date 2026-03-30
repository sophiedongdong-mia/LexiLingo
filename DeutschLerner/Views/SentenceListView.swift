import SwiftUI

struct SentenceListView: View {
    let sentencePairs: [SentencePair]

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
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Translating...")
                                .font(.callout)
                                .foregroundStyle(.tertiary)
                                .italic()
                        }
                    }
                    .padding(.horizontal)

                    if pair.id != sentencePairs.last?.id {
                        Divider()
                            .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
    }
}
