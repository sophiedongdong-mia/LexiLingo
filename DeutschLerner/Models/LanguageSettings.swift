import Foundation
import SwiftUI

enum SupportedLanguage: String, CaseIterable, Identifiable, Codable {
    case german = "de"
    case english = "en"
    case chinese = "zh"
    case french = "fr"
    case spanish = "es"
    case japanese = "ja"
    case korean = "ko"
    case italian = "it"
    case portuguese = "pt"
    case russian = "ru"
    case arabic = "ar"
    case dutch = "nl"
    case polish = "pl"
    case turkish = "tr"
    case swedish = "sv"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .german: "German"
        case .english: "English"
        case .french: "French"
        case .spanish: "Spanish"
        case .italian: "Italian"
        case .portuguese: "Portuguese"
        case .chinese: "Chinese"
        case .japanese: "Japanese"
        case .korean: "Korean"
        case .russian: "Russian"
        case .arabic: "Arabic"
        case .dutch: "Dutch"
        case .polish: "Polish"
        case .turkish: "Turkish"
        case .swedish: "Swedish"
        }
    }

    var flag: String {
        switch self {
        case .german: "🇩🇪"
        case .english: "🇬🇧"
        case .french: "🇫🇷"
        case .spanish: "🇪🇸"
        case .italian: "🇮🇹"
        case .portuguese: "🇵🇹"
        case .chinese: "🇨🇳"
        case .japanese: "🇯🇵"
        case .korean: "🇰🇷"
        case .russian: "🇷🇺"
        case .arabic: "🇸🇦"
        case .dutch: "🇳🇱"
        case .polish: "🇵🇱"
        case .turkish: "🇹🇷"
        case .swedish: "🇸🇪"
        }
    }
}

enum DictionarySource: String, CaseIterable, Identifiable {
    case dictCC = "dict.cc"
    case leo = "LEO.org"
    case wordReference = "WordReference"
    case wiktionary = "Wiktionary"
    case pons = "PONS"
    case reverso = "Reverso"
    case babla = "Bab.la"
    case linguee = "Linguee"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .dictCC: "Best for German-English pairs"
        case .leo: "German pairs with grammar info and forums"
        case .wordReference: "Best for Romance languages (FR/ES/IT/PT) with English"
        case .wiktionary: "Works for all languages, community-driven"
        case .pons: "Excellent for European languages including Chinese"
        case .reverso: "Contextual translations with example sentences"
        case .babla: "Community dictionary with phrases and conjugations"
        case .linguee: "Parallel corpus search, great for context"
        }
    }

    func url(for word: String, from source: SupportedLanguage, to target: SupportedLanguage) -> URL? {
        let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? word
        switch self {
        case .dictCC:
            let langPair = dictCCLanguagePair(from: source, to: target)
            return URL(string: "https://\(langPair)dict.cc/?s=\(encoded)")
        case .leo:
            let langPair = leoLanguagePair(from: source, to: target)
            return URL(string: "https://dict.leo.org/\(langPair)/\(encoded)")
        case .wordReference:
            let langPair = wordReferencePair(from: source, to: target)
            return URL(string: "https://www.wordreference.com/\(langPair)/\(encoded)")
        case .wiktionary:
            let lang = target == .english ? "en" : target.rawValue
            return URL(string: "https://\(lang).wiktionary.org/wiki/\(encoded)")
        case .pons:
            let langPair = ponsPair(from: source, to: target)
            return URL(string: "https://en.pons.com/translate/\(langPair)/\(encoded)")
        case .reverso:
            let langPair = reversoLanguagePair(from: source, to: target)
            return URL(string: "https://context.reverso.net/translation/\(langPair)/\(encoded)")
        case .babla:
            let langPair = bablaLanguagePair(from: source, to: target)
            return URL(string: "https://en.bab.la/dictionary/\(langPair)/\(encoded)")
        case .linguee:
            let langPair = lingueeLanguagePair(from: source, to: target)
            if let pair = langPair {
                return URL(string: "https://www.linguee.com/\(pair)/search?query=\(encoded)")
            }
            // Fallback to DeepL-powered Linguee
            return URL(string: "https://www.linguee.com/german-english/search?query=\(encoded)")
        }
    }

    func supports(from source: SupportedLanguage, to target: SupportedLanguage) -> Bool {
        switch self {
        case .dictCC:
            let pair = Set([source, target])
            return pair.contains(.german) || pair.contains(.english)
        case .leo:
            let pair = Set([source, target])
            let leoTargets: Set<SupportedLanguage> = [.english, .french, .spanish, .italian, .portuguese, .russian, .polish, .chinese]
            return pair.contains(.german) && !pair.intersection(leoTargets).isEmpty
        case .wordReference:
            let pair = Set([source, target])
            return pair.contains(.english) && (pair.contains(.french) || pair.contains(.spanish) || pair.contains(.italian) || pair.contains(.portuguese) || pair.contains(.german) || pair.contains(.arabic) || pair.contains(.japanese) || pair.contains(.korean) || pair.contains(.chinese) || pair.contains(.polish) || pair.contains(.turkish) || pair.contains(.russian))
        case .wiktionary:
            return true
        case .pons:
            let supported: Set<SupportedLanguage> = [.german, .english, .french, .spanish, .italian, .portuguese, .polish, .russian, .turkish, .chinese, .arabic, .dutch, .swedish]
            return supported.contains(source) && supported.contains(target)
        case .reverso:
            let supported: Set<SupportedLanguage> = [.german, .english, .french, .spanish, .italian, .portuguese, .russian, .chinese, .arabic, .japanese, .korean, .dutch, .polish, .turkish, .swedish]
            return supported.contains(source) && supported.contains(target)
        case .babla:
            let supported: Set<SupportedLanguage> = [.german, .english, .french, .spanish, .italian, .portuguese, .russian, .chinese, .arabic, .japanese, .korean, .dutch, .polish, .turkish, .swedish]
            return supported.contains(source) && supported.contains(target)
        case .linguee:
            let supported: Set<SupportedLanguage> = [.german, .english, .french, .spanish, .italian, .portuguese, .russian, .chinese, .japanese, .dutch, .polish, .swedish]
            return supported.contains(source) && supported.contains(target)
        }
    }

    static func recommended(from source: SupportedLanguage, to target: SupportedLanguage) -> DictionarySource {
        let pair = Set([source, target])

        // German-English → dict.cc is the gold standard
        if pair == Set([SupportedLanguage.german, .english]) {
            return .dictCC
        }

        // German-Chinese → Reverso has the best contextual DE-ZH support
        if pair == Set([SupportedLanguage.german, .chinese]) {
            return .reverso
        }

        // German with Asian languages → Reverso or Bab.la
        let asian: Set<SupportedLanguage> = [.chinese, .japanese, .korean]
        if pair.contains(.german) && !pair.intersection(asian).isEmpty {
            return .reverso
        }

        // German with European languages → LEO
        if pair.contains(.german) {
            return .leo
        }

        // Romance languages with English → WordReference
        let romance: Set<SupportedLanguage> = [.french, .spanish, .italian, .portuguese]
        if pair.contains(.english) && !pair.intersection(romance).isEmpty {
            return .wordReference
        }

        // Asian languages with English → Reverso
        if pair.contains(.english) && !pair.intersection(asian).isEmpty {
            return .reverso
        }

        // European languages → PONS
        let european: Set<SupportedLanguage> = [.english, .french, .spanish, .italian, .portuguese, .polish, .russian, .turkish, .dutch, .swedish]
        if european.contains(source) && european.contains(target) {
            return .pons
        }

        // Everything else → Reverso (widest language support)
        return .reverso
    }

    private func dictCCLanguagePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        let pair = Set([source.rawValue, target.rawValue])
        if pair == Set(["de", "en"]) { return "" }
        if pair.contains("de") && pair.contains("fr") { return "defr." }
        if pair.contains("de") && pair.contains("es") { return "dees." }
        if pair.contains("de") && pair.contains("it") { return "deit." }
        if pair.contains("de") && pair.contains("pt") { return "dept." }
        if pair.contains("de") && pair.contains("nl") { return "denl." }
        if pair.contains("de") && pair.contains("pl") { return "depl." }
        if pair.contains("de") && pair.contains("sv") { return "desv." }
        if pair.contains("de") && pair.contains("ru") { return "deru." }
        if pair.contains("de") && pair.contains("tr") { return "detr." }
        if pair.contains("en") && pair.contains("fr") { return "enfr." }
        if pair.contains("en") && pair.contains("es") { return "enes." }
        if pair.contains("en") && pair.contains("it") { return "enit." }
        if pair.contains("en") && pair.contains("pt") { return "enpt." }
        if pair.contains("en") && pair.contains("ru") { return "enru." }
        return "\(source.rawValue)\(target.rawValue)."
    }

    private func leoLanguagePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        let pair = Set([source.rawValue, target.rawValue])
        if pair == Set(["de", "en"]) { return "german-english" }
        if pair == Set(["de", "fr"]) { return "german-french" }
        if pair == Set(["de", "es"]) { return "german-spanish" }
        if pair == Set(["de", "it"]) { return "german-italian" }
        if pair == Set(["de", "pt"]) { return "german-portuguese" }
        if pair == Set(["de", "ru"]) { return "german-russian" }
        if pair == Set(["de", "pl"]) { return "german-polish" }
        if pair == Set(["de", "zh"]) { return "chinesisch-deutsch" }
        if pair == Set(["en", "fr"]) { return "english-french" }
        if pair == Set(["en", "es"]) { return "english-spanish" }
        return "german-english"
    }

    private func wordReferencePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        return "\(source.rawValue)\(target.rawValue)"
    }

    private func ponsPair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        let names: [String: String] = [
            "de": "german", "en": "english", "fr": "french", "es": "spanish",
            "it": "italian", "pt": "portuguese", "pl": "polish", "ru": "russian",
            "tr": "turkish", "zh": "chinese", "ar": "arabic", "nl": "dutch", "sv": "swedish"
        ]
        let src = names[source.rawValue] ?? "german"
        let tgt = names[target.rawValue] ?? "english"
        return "\(src)-\(tgt)"
    }

    private func reversoLanguagePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        let names: [String: String] = [
            "de": "german", "en": "english", "fr": "french", "es": "spanish",
            "it": "italian", "pt": "portuguese", "pl": "polish", "ru": "russian",
            "tr": "turkish", "zh": "chinese", "ar": "arabic", "nl": "dutch",
            "ja": "japanese", "ko": "korean", "sv": "swedish"
        ]
        let src = names[source.rawValue] ?? "german"
        let tgt = names[target.rawValue] ?? "english"
        return "\(src)-\(tgt)"
    }

    private func bablaLanguagePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String {
        let names: [String: String] = [
            "de": "german", "en": "english", "fr": "french", "es": "spanish",
            "it": "italian", "pt": "portuguese", "pl": "polish", "ru": "russian",
            "tr": "turkish", "zh": "chinese", "ar": "arabic", "nl": "dutch",
            "ja": "japanese", "ko": "korean", "sv": "swedish"
        ]
        let src = names[source.rawValue] ?? "german"
        let tgt = names[target.rawValue] ?? "english"
        return "\(src)-\(tgt)"
    }

    private func lingueeLanguagePair(from source: SupportedLanguage, to target: SupportedLanguage) -> String? {
        let names: [String: String] = [
            "de": "german", "en": "english", "fr": "french", "es": "spanish",
            "it": "italian", "pt": "portuguese", "pl": "polish", "ru": "russian",
            "zh": "chinese", "ja": "japanese", "nl": "dutch", "sv": "swedish"
        ]
        guard let src = names[source.rawValue], let tgt = names[target.rawValue] else { return nil }
        return "\(src)-\(tgt)"
    }
}

enum ReminderFrequency: String, CaseIterable, Identifiable {
    case everyDay = "Every Day"
    case every2Days = "Every 2 Days"
    case every3Days = "Every 3 Days"
    case weekly = "Weekly"

    var id: String { rawValue }

    var dayInterval: Int {
        switch self {
        case .everyDay: 1
        case .every2Days: 2
        case .every3Days: 3
        case .weekly: 7
        }
    }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case purple = "Purple"
    case ivory = "Ivory"

    var id: String { rawValue }

    var colorScheme: ColorScheme {
        switch self {
        case .purple: .dark
        case .ivory: .light
        }
    }
}

@Observable
final class LanguageSettings {
    var sourceLanguage: SupportedLanguage {
        didSet { save() }
    }
    var targetLanguage: SupportedLanguage {
        didSet { save() }
    }
    var preferredDictionary: DictionarySource {
        didSet { save() }
    }
    var selectedTheme: AppTheme {
        didSet {
            Theme.current = selectedTheme
            save()
        }
    }
    var remindersEnabled: Bool {
        didSet { save() }
    }
    var reminderTime: Date {
        didSet { save() }
    }
    var reminderFrequency: ReminderFrequency {
        didSet { save() }
    }

    init() {
        let defaults = UserDefaults.standard
        if let src = defaults.string(forKey: "sourceLanguage"),
           let lang = SupportedLanguage(rawValue: src) {
            sourceLanguage = lang
        } else {
            sourceLanguage = .german
        }
        if let tgt = defaults.string(forKey: "targetLanguage"),
           let lang = SupportedLanguage(rawValue: tgt) {
            targetLanguage = lang
        } else {
            targetLanguage = .english
        }
        if let dict = defaults.string(forKey: "preferredDictionary"),
           let d = DictionarySource(rawValue: dict) {
            preferredDictionary = d
        } else {
            preferredDictionary = .dictCC
        }
        if let thm = defaults.string(forKey: "selectedTheme") {
            // Migrate old "Obsidian" theme name to "Purple"
            let mapped = (thm == "Obsidian") ? "Purple" : thm
            selectedTheme = AppTheme(rawValue: mapped) ?? .purple
        } else {
            selectedTheme = .purple
        }
        remindersEnabled = defaults.bool(forKey: "remindersEnabled")
        if let savedTime = defaults.object(forKey: "reminderTime") as? Date {
            reminderTime = savedTime
        } else {
            // Default to 9:00 AM
            var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
            components.hour = 9
            components.minute = 0
            reminderTime = Calendar.current.date(from: components) ?? .now
        }
        if let freq = defaults.string(forKey: "reminderFrequency"),
           let f = ReminderFrequency(rawValue: freq) {
            reminderFrequency = f
        } else {
            reminderFrequency = .everyDay
        }
        Theme.current = selectedTheme
    }

    private func save() {
        let defaults = UserDefaults.standard
        defaults.set(sourceLanguage.rawValue, forKey: "sourceLanguage")
        defaults.set(targetLanguage.rawValue, forKey: "targetLanguage")
        defaults.set(preferredDictionary.rawValue, forKey: "preferredDictionary")
        defaults.set(selectedTheme.rawValue, forKey: "selectedTheme")
        defaults.set(remindersEnabled, forKey: "remindersEnabled")
        defaults.set(reminderTime, forKey: "reminderTime")
        defaults.set(reminderFrequency.rawValue, forKey: "reminderFrequency")
    }

    var sourceLocale: Locale.Language {
        Locale.Language(identifier: sourceLanguage.rawValue)
    }

    var targetLocale: Locale.Language {
        Locale.Language(identifier: targetLanguage.rawValue)
    }

    var languagePairLabel: String {
        "\(sourceLanguage.flag) \(sourceLanguage.displayName) → \(targetLanguage.flag) \(targetLanguage.displayName)"
    }

    var recommendedDictionary: DictionarySource {
        DictionarySource.recommended(from: sourceLanguage, to: targetLanguage)
    }
}
