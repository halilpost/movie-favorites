import Foundation

final class SearchHistoryStore {
    private let userDefaults: UserDefaults
    private let key = "search_history"
    private let maxCount = 10

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func load() -> [String] {
        userDefaults.stringArray(forKey: key) ?? []
    }

    func add(_ query: String) {
        var history = load()
        history.removeAll { $0.caseInsensitiveCompare(query) == .orderedSame }
        history.insert(query, at: 0)
        if history.count > maxCount {
            history = Array(history.prefix(maxCount))
        }
        userDefaults.set(history, forKey: key)
    }

    func clear() {
        userDefaults.removeObject(forKey: key)
    }
}
