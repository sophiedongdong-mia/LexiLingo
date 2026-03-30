import SwiftUI
import SwiftData
import Translation

struct TappableGermanTextView: View {
    let sentence: String
    let sentenceTranslation: String

    @Environment(LanguageSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Query private var savedWords: [SavedWord]

    @State private var highlightedWords: Set<Int> = []
    @State private var wordTranslations: [Int: String] = [:]
    @State private var translatingIndices: Set<Int> = []
    @State private var translationConfig: TranslationSession.Configuration?
    @State private var pendingWordIndex: Int?
    @State private var pendingCleanWord: String?
    @State private var justSavedWords: Set<Int> = []

    private var words: [String] {
        sentence.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Row of tappable words
            FlowLayout(spacing: 2) {
                ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                    wordChip(index: index, word: word)
                }
            }

            // Translation panels (completely separate from the flow layout)
            ForEach(Array(highlightedWords.sorted()), id: \.self) { index in
                if index < words.count {
                    let word = words[index]
                    let cleanWord = word.trimmingCharacters(in: .punctuationCharacters)
                    translationPanel(index: index, displayWord: word, cleanWord: cleanWord)
                }
            }
        }
        .translationTask(translationConfig) { session in
            guard let index = pendingWordIndex, let cleanWord = pendingCleanWord else { return }
            do {
                let response = try await session.translate(cleanWord)
                wordTranslations[index] = response.targetText
            } catch {
                wordTranslations[index] = "?"
            }
            translatingIndices.remove(index)
        }
    }

    @ViewBuilder
    private func wordChip(index: Int, word: String) -> some View {
        let isHighlighted = highlightedWords.contains(index)
        let cleanWord = word.trimmingCharacters(in: .punctuationCharacters)

        Text(word)
            .font(.body)
            .foregroundStyle(isHighlighted ? .white : .primary)
            .padding(.vertical, 2)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(isHighlighted ? Color.blue : Color.clear)
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.blue.opacity(0.3))
                    .offset(y: 1)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if isHighlighted {
                    highlightedWords.remove(index)
                } else {
                    highlightedWords.insert(index)
                    if wordTranslations[index] == nil && !cleanWord.isEmpty {
                        translateWord(index: index, cleanWord: cleanWord)
                    }
                }
            }
    }

    @ViewBuilder
    private func translationPanel(index: Int, displayWord: String, cleanWord: String) -> some View {
        let isSaved = justSavedWords.contains(index) || isWordSaved(cleanWord)

        HStack(spacing: 8) {
            Text(displayWord)
                .font(.caption.bold())
                .foregroundStyle(.blue)

            if translatingIndices.contains(index) {
                ProgressView()
                    .controlSize(.mini)
                Spacer()
            } else if let translation = wordTranslations[index] {
                Text("= \(translation)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .italic()

                Spacer()

                // Save button — using onTapGesture for maximum reliability
                HStack(spacing: 3) {
                    Image(systemName: isSaved ? "checkmark.circle.fill" : "plus.circle.fill")
                    Text(isSaved ? "Saved" : "Save")
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(isSaved ? .green : .white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isSaved ? Color.green.opacity(0.15) : Color.orange)
                )
                .contentShape(Capsule())
                .onTapGesture {
                    guard !isSaved else { return }
                    doSaveWord(index: index, cleanWord: cleanWord, translation: translation)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func translateWord(index: Int, cleanWord: String) {
        translatingIndices.insert(index)
        pendingWordIndex = index
        pendingCleanWord = cleanWord
        if translationConfig == nil {
            translationConfig = .init(
                source: settings.sourceLocale,
                target: settings.targetLocale
            )
        } else {
            translationConfig?.invalidate()
        }
    }

    private func isWordSaved(_ word: String) -> Bool {
        savedWords.contains { $0.sourceWord.lowercased() == word.lowercased() }
    }

    private func doSaveWord(index: Int, cleanWord: String, translation: String) {
        let newWord = SavedWord(
            sourceWord: cleanWord,
            translatedWord: translation,
            sourceLanguage: settings.sourceLanguage.rawValue,
            targetLanguage: settings.targetLanguage.rawValue,
            contextSentence: sentence
        )
        modelContext.insert(newWord)
        do {
            try modelContext.save()
            justSavedWords.insert(index)
            print("[LinguaLens] Saved word: \(cleanWord) = \(translation)")
        } catch {
            print("[LinguaLens] Failed to save word: \(error)")
        }
    }
}
