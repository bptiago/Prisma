import Foundation

final class UserStorage {
    private let usedMinutesKey = "UsedMinutes"
    private let usageCountKey = "UsageCount"
    private let defaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.defaults = userDefaults
        initializeUsageDefaults()
    }

    private func initializeUsageDefaults() {
        if defaults.object(forKey: usedMinutesKey) == nil {
            defaults.set(0.0, forKey: usedMinutesKey)
        }
        if defaults.object(forKey: usageCountKey) == nil {
            defaults.set(0, forKey: usageCountKey)
        }
    }

    func addToUsedMinutes(_ minutes: Double) {
        let current = defaults.double(forKey: usedMinutesKey)
        defaults.set(current + minutes, forKey: usedMinutesKey)
    }

    func incrementUsageCount() {
        let current = defaults.integer(forKey: usageCountKey)
        defaults.set(current + 1, forKey: usageCountKey)
    }

    func getUsedMinutes() -> Double {
        defaults.double(forKey: usedMinutesKey)
    }

    func getUsageCount() -> Int {
        defaults.integer(forKey: usageCountKey)
    }
}
