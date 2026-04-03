import Foundation

struct TranslationTracker {
    private let countKey = "dailyTranslationCount"
    private let dateKey = "dailyTranslationDate"

    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: .now)
    }

    var todayCount: Int {
        let defaults = UserDefaults.standard
        let savedDate = defaults.string(forKey: dateKey) ?? ""
        if savedDate != todayString {
            return 0
        }
        return defaults.integer(forKey: countKey)
    }

    func canTranslate(isPro: Bool) -> Bool {
        if isPro { return true }
        return todayCount < ProConstants.freeTranslationsPerDay
    }

    func remainingToday(isPro: Bool) -> Int {
        if isPro { return .max }
        return max(0, ProConstants.freeTranslationsPerDay - todayCount)
    }

    func incrementCount() {
        let defaults = UserDefaults.standard
        let today = todayString
        let savedDate = defaults.string(forKey: dateKey) ?? ""
        if savedDate != today {
            defaults.set(today, forKey: dateKey)
            defaults.set(1, forKey: countKey)
        } else {
            defaults.set(todayCount + 1, forKey: countKey)
        }
    }
}
