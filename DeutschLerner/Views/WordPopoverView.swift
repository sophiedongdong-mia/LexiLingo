import SwiftUI
import SwiftData
import Translation

struct WordPopoverView: View {
    let sourceWord: String
    let contextSentence: String?
    let onDismiss: () -> Void

    @Environment(LanguageSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Query private var savedWords: [SavedWord]

    @State private var translatedWord: String = ""
    @State private var isTranslating: Bool = true
    @State private var translationConfig: TranslationSession.Configuration?
    @State private var alreadySaved: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button { onDismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.textSecondary)
                        .font(.title3)
                }
            }

            Text(sourceWord)
                .font(.title2.bold())
                .foregroundStyle(Theme.textPrimary)

            if isTranslating {
                ProgressView("Translating...")
                    .tint(Theme.accent)
            } else if !translatedWord.isEmpty {
                Text(translatedWord)
                    .font(.title3)
                    .foregroundStyle(Theme.textSecondary)
            }

            if !isTranslating {
                if alreadySaved || isWordAlreadySaved() {
                    Label("Saved", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(Theme.success)
                } else {
                    Button {
                        saveWord()
                    } label: {
                        Label("Add to Word List", systemImage: "plus.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Theme.bgCard)
        .onAppear {
            translationConfig = .init(
                source: settings.sourceLocale,
                target: settings.targetLocale
            )
        }
        .translationTask(translationConfig) { session in
            do {
                let response = try await session.translate(sourceWord)
                translatedWord = response.targetText
            } catch {
                translatedWord = "Translation unavailable"
            }
            isTranslating = false
        }
    }

    private func isWordAlreadySaved() -> Bool {
        savedWords.contains { $0.sourceWord.lowercased() == sourceWord.lowercased() }
    }

    private func saveWord() {
        let word = SavedWord(
            sourceWord: sourceWord,
            translatedWord: translatedWord,
            sourceLanguage: settings.sourceLanguage.rawValue,
            targetLanguage: settings.targetLanguage.rawValue,
            contextSentence: contextSentence
        )
        modelContext.insert(word)
        alreadySaved = true
    }
}
