import SwiftUI
import SwiftData

struct ArticleDetailView: View {
    let article: SavedArticle

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        if let src = article.sourceLang, let tgt = article.targetLang {
                            Text("\(src.flag) \(src.displayName) → \(tgt.flag) \(tgt.displayName)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }

                    Text(article.dateAdded, format: .dateTime.day().month(.wide).year().hour().minute())
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Side-by-side sentences
                let sourceLines = article.sourceText.components(separatedBy: "\n")
                let translatedLines = article.translatedText.components(separatedBy: "\n")

                ForEach(Array(sourceLines.enumerated()), id: \.offset) { index, sourceLine in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sourceLine)
                            .font(.body)

                        if index < translatedLines.count {
                            Text(translatedLines[index])
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if index < sourceLines.count - 1 {
                        Divider()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
    }
}
