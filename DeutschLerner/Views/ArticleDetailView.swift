import SwiftUI
import SwiftData

struct ArticleDetailView: View {
    let article: SavedArticle
    @Query private var savedWords: [SavedWord]

    private var highlightedSet: Set<String> {
        var words = Set(article.highlightedWords.map { $0.lowercased() })
        let allText = article.sourceText.lowercased()
        for word in savedWords {
            if allText.contains(word.sourceWord.lowercased()) {
                words.insert(word.sourceWord.lowercased())
            }
        }
        return words
    }

    private var wordTranslations: [String: String] {
        var dict: [String: String] = [:]
        for word in savedWords {
            dict[word.sourceWord.lowercased()] = word.translatedWord
        }
        return dict
    }

    private var highlightedTranslationPhrases: Set<String> {
        var phrases = Set<String>()
        let allSourceText = article.sourceText.lowercased()
        for word in savedWords {
            if allSourceText.contains(word.sourceWord.lowercased()) {
                phrases.insert(word.translatedWord.lowercased())
            }
        }
        return phrases
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(article.title)
                        .font(.title3.bold())
                        .foregroundStyle(Theme.textPrimary)

                    HStack(spacing: 8) {
                        if let src = article.sourceLang, let tgt = article.targetLang {
                            Text("\(src.flag) \(src.displayName) → \(tgt.flag) \(tgt.displayName)")
                                .font(.subheadline)
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                    }

                    Text(article.dateAdded, format: .dateTime.day().month(.wide).year().hour().minute())
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)

                    if !article.highlightedWords.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "bookmark.fill")
                                .font(.caption2)
                            Text("\(highlightedSet.count) saved words in this article")
                                .font(.caption)
                        }
                        .foregroundStyle(Theme.accent)
                    }
                }
                .padding()
                .background(Theme.bgCard)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))

                // Sentences with highlighted words
                let sourceLines = article.sourceText.components(separatedBy: "\n")
                let translatedLines = article.translatedText.components(separatedBy: "\n")

                ForEach(Array(sourceLines.enumerated()), id: \.offset) { index, sourceLine in
                    VStack(alignment: .leading, spacing: 6) {
                        HighlightedTextView(
                            text: sourceLine,
                            highlightedWords: highlightedSet,
                            wordTranslations: wordTranslations
                        )

                        if index < translatedLines.count {
                            HighlightedTranslationView(
                                text: translatedLines[index],
                                highlightedPhrases: highlightedTranslationPhrases
                            )
                        }
                    }

                    if index < sourceLines.count - 1 {
                        Divider()
                            .overlay(Theme.separator)
                    }
                }
            }
            .padding()
        }
        .background(Theme.bg)
        .scrollBounceBehavior(.basedOnSize)
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Renders translation text with saved translation phrases highlighted
private struct HighlightedTranslationView: View {
    let text: String
    let highlightedPhrases: Set<String>

    private var segments: [(String, Bool)] {
        guard !highlightedPhrases.isEmpty else {
            return [(text, false)]
        }

        let lowerText = text.lowercased()
        var highlights: [(Range<String.Index>, String)] = []
        for phrase in highlightedPhrases {
            var searchStart = lowerText.startIndex
            while let range = lowerText.range(of: phrase, range: searchStart..<lowerText.endIndex) {
                let before = range.lowerBound == lowerText.startIndex ||
                    !lowerText[lowerText.index(before: range.lowerBound)].isLetter
                let after = range.upperBound == lowerText.endIndex ||
                    !lowerText[range.upperBound].isLetter
                if before && after {
                    highlights.append((range, String(text[range])))
                }
                searchStart = range.upperBound
            }
        }

        if highlights.isEmpty {
            return [(text, false)]
        }

        highlights.sort { $0.0.lowerBound < $1.0.lowerBound }

        var result: [(String, Bool)] = []
        var current = text.startIndex
        for (range, matched) in highlights {
            if range.lowerBound > current {
                result.append((String(text[current..<range.lowerBound]), false))
            }
            if range.lowerBound >= current {
                result.append((matched, true))
                current = range.upperBound
            }
        }
        if current < text.endIndex {
            result.append((String(text[current..<text.endIndex]), false))
        }
        return result
    }

    var body: some View {
        segments.reduce(Text("")) { result, segment in
            let (str, isHighlighted) = segment
            if isHighlighted {
                return result + Text(str)
                    .font(.callout)
                    .foregroundColor(Theme.warning)
                    .fontWeight(.semibold)
                    .underline(true, color: Theme.warning.opacity(0.3))
            } else {
                return result + Text(str)
                    .font(.callout)
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }
}

/// Renders text with saved words highlighted in accent color
private struct HighlightedTextView: View {
    let text: String
    let highlightedWords: Set<String>
    let wordTranslations: [String: String]

    @State private var tappedWord: String?

    private var tokens: [String] {
        text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            FlowLayout(spacing: 2) {
                ForEach(Array(tokens.enumerated()), id: \.offset) { _, token in
                    let clean = token.trimmingCharacters(in: .punctuationCharacters).lowercased()
                    let isHighlighted = highlightedWords.contains(clean)

                    Text(token)
                        .font(.body)
                        .foregroundStyle(isHighlighted ? Theme.accentLight : Theme.textPrimary)
                        .fontWeight(isHighlighted ? .semibold : .regular)
                        .underline(isHighlighted, color: Theme.accent.opacity(0.3))
                        .padding(.vertical, 1)
                        .padding(.horizontal, 1)
                        .onTapGesture {
                            if isHighlighted {
                                tappedWord = (tappedWord == clean) ? nil : clean
                            }
                        }
                }
            }

            if let word = tappedWord, let translation = wordTranslations[word] {
                HStack(spacing: 4) {
                    Image(systemName: "bookmark.fill")
                        .font(.caption2)
                    Text("\(word) = \(translation)")
                        .font(.caption)
                        .italic()
                }
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.accentSubtle)
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }
}
