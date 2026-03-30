import NaturalLanguage

enum WordFormHelper {

    /// Get the lemma (base/dictionary form) of a word in the given language.
    /// e.g. "trägt" → "tragen", "Ketten" → "Kette"
    static func lemma(for word: String, language: String) -> String? {
        let tagger = NLTagger(tagSchemes: [.lemma])
        tagger.string = word
        tagger.setLanguage(NLLanguage(rawValue: language), range: word.startIndex..<word.endIndex)

        var result: String?
        tagger.enumerateTags(in: word.startIndex..<word.endIndex, unit: .word, scheme: .lemma) { tag, _ in
            if let tag = tag {
                result = tag.rawValue
            }
            return true
        }
        return result
    }

    /// Detect if a word is likely a noun in the given language.
    /// German nouns are capitalized, so we also check that as a strong hint.
    static func isNoun(word: String, language: String) -> Bool {
        // German-specific: nouns are capitalized
        if language == "de" && word.first?.isUppercase == true {
            return true
        }

        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = word
        tagger.setLanguage(NLLanguage(rawValue: language), range: word.startIndex..<word.endIndex)

        var result = false
        tagger.enumerateTags(in: word.startIndex..<word.endIndex, unit: .word, scheme: .lexicalClass) { tag, _ in
            if tag == .noun {
                result = true
            }
            return true
        }
        return result
    }

    /// Detect if a word is likely a verb.
    static func isVerb(word: String, language: String) -> Bool {
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = word
        tagger.setLanguage(NLLanguage(rawValue: language), range: word.startIndex..<word.endIndex)

        var result = false
        tagger.enumerateTags(in: word.startIndex..<word.endIndex, unit: .word, scheme: .lexicalClass) { tag, _ in
            if tag == .verb {
                result = true
            }
            return true
        }
        return result
    }

    /// Build a dictionary display form for the word.
    /// - For German nouns: returns the lemma (article will be added via translation later)
    /// - For verbs: returns the infinitive (lemma)
    /// - Otherwise: returns the lemma or original word
    static func dictionaryForm(for word: String, language: String) -> String {
        let base = lemma(for: word, language: language) ?? word

        // For German, capitalize nouns
        if language == "de" && isNoun(word: word, language: language) {
            return base.prefix(1).uppercased() + base.dropFirst()
        }

        return base
    }
}
