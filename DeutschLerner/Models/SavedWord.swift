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
    var baseForm: String?
    var article: String?
    var isNoun: Bool
    var isVerb: Bool
    var rating: Int

    init(sourceWord: String, translatedWord: String, sourceLanguage: String, targetLanguage: String, contextSentence: String? = nil) {
        self.sourceWord = sourceWord
        self.translatedWord = translatedWord
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.dateAdded = .now
        self.contextSentence = contextSentence
        self.isNoun = false
        self.isVerb = false
        self.rating = 0

        // Compute base form at creation time
        let lemma = WordFormHelper.dictionaryForm(for: sourceWord, language: sourceLanguage)
        self.baseForm = (lemma != sourceWord) ? lemma : nil
        self.isNoun = WordFormHelper.isNoun(word: sourceWord, language: sourceLanguage)
        self.isVerb = WordFormHelper.isVerb(word: sourceWord, language: sourceLanguage)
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

    /// The best display form for the word list
    /// e.g. "die Kette" for nouns, "tragen" for verbs
    var displayForm: String {
        let base = baseForm ?? sourceWord

        // For German nouns, show with article if available
        if sourceLanguage == "de" && isNoun {
            if let art = article {
                return "\(art) \(base)"
            }
            return base
        }

        // For verbs, show the infinitive
        if isVerb, let bf = baseForm {
            return bf
        }

        return base
    }

    /// Short label showing what form this is
    var formLabel: String? {
        if isNoun && sourceLanguage == "de" {
            if baseForm != nil && baseForm?.lowercased() != sourceWord.lowercased() {
                return "noun · from \"\(sourceWord)\""
            }
            return "noun"
        }
        if isVerb {
            if let bf = baseForm, bf.lowercased() != sourceWord.lowercased() {
                return "verb · from \"\(sourceWord)\""
            }
            return "verb"
        }
        return nil
    }
}
