import Foundation
import Translation

@Observable
final class TextTranslationViewModel {
    var inputText: String = ""
    var sentencePairs: [SentencePair] = []
    var isTranslating: Bool = false
    var translationConfiguration: TranslationSession.Configuration?
    var errorMessage: String?
    var languageAvailable: Bool?

    private var pendingSentences: [String] = []

    func checkAvailability(settings: LanguageSettings) async {
        let availability = LanguageAvailability()
        let status = await availability.status(
            from: settings.sourceLocale,
            to: settings.targetLocale
        )
        switch status {
        case .installed:
            languageAvailable = true
        case .supported:
            languageAvailable = true
        case .unsupported:
            languageAvailable = false
            errorMessage = "\(settings.sourceLanguage.displayName) → \(settings.targetLanguage.displayName) translation is not supported on this device."
        @unknown default:
            languageAvailable = true
        }
    }

    func startTranslation(settings: LanguageSettings) {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        pendingSentences = SentenceSplitter.split(trimmed)
        sentencePairs = pendingSentences.map { SentencePair(source: $0, translated: "") }
        isTranslating = true
        errorMessage = nil

        let config = TranslationSession.Configuration(
            source: settings.sourceLocale,
            target: settings.targetLocale
        )
        if translationConfiguration == nil {
            translationConfiguration = config
        } else {
            translationConfiguration?.invalidate()
        }
    }

    func performBatchTranslation(using session: TranslationSession) async {
        guard !pendingSentences.isEmpty else {
            isTranslating = false
            return
        }
        do {
            let requests = pendingSentences.enumerated().map { index, sentence in
                TranslationSession.Request(sourceText: sentence, clientIdentifier: "\(index)")
            }

            let responses = try await session.translations(from: requests)
            for response in responses {
                if let idStr = response.clientIdentifier, let index = Int(idStr),
                   index < sentencePairs.count {
                    sentencePairs[index].translated = response.targetText
                }
            }
        } catch {
            errorMessage = "Translation failed: \(error.localizedDescription)"
        }
        isTranslating = false
    }
}
