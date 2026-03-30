import Foundation
import SwiftData

@Model
final class SavedArticle: Hashable {
    var sourceText: String
    var translatedText: String
    var sourceLanguage: String
    var targetLanguage: String
    var dateAdded: Date
    var title: String
    var highlightedWords: [String]

    init(sourceText: String, translatedText: String, sourceLanguage: String, targetLanguage: String, title: String? = nil, highlightedWords: [String] = []) {
        self.sourceText = sourceText
        self.translatedText = translatedText
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.dateAdded = .now
        self.highlightedWords = highlightedWords

        if let title = title, !title.isEmpty {
            self.title = title
        } else {
            // Auto-generate from first sentence
            let firstLine = sourceText.components(separatedBy: .newlines).first ?? sourceText
            let preview = String(firstLine.prefix(60))
            self.title = preview.count < firstLine.count ? preview + "..." : preview
        }
    }

    static func == (lhs: SavedArticle, rhs: SavedArticle) -> Bool {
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
