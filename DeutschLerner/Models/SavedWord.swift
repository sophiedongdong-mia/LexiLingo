import Foundation
import SwiftData

@Model
final class SavedWord: Hashable {
    var sourceWord: String
    var translatedWord: String
    var sourceLanguage: String
    var targetLanguage: String
    var dateAdded: Date
    var contextSentence: String?

    init(sourceWord: String, translatedWord: String, sourceLanguage: String, targetLanguage: String, contextSentence: String? = nil) {
        self.sourceWord = sourceWord
        self.translatedWord = translatedWord
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.dateAdded = .now
        self.contextSentence = contextSentence
    }

    static func == (lhs: SavedWord, rhs: SavedWord) -> Bool {
        lhs.persistentModelID == rhs.persistentModelID
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(persistentModelID)
    }

    var sourceLang: SupportedLanguage? {
        SupportedLanguage(rawValue: sourceLanguage)
    }

    var targetLang: SupportedLanguage? {
        SupportedLanguage(rawValue: targetLanguage)
    }
}
