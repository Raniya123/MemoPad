import Foundation

/// App Group backed persistence for cross-target widget data.
enum SharedStore {
    private enum Constants {
        static let appGroupId = "group.com.memopad.shared"
        static let lastRecordedAtKey = "lastRecordedAt"
        static let pendingRecordDeepLinkKey = "pendingRecordDeepLink"
    }

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: Constants.appGroupId)
    }

    /// Returns the last time a recording action was initiated, if any.
    static func lastRecordedAt() -> Date? {
        guard let defaults else { return nil }
        let t = defaults.double(forKey: Constants.lastRecordedAtKey)
        guard t > 0 else { return nil }
        return Date(timeIntervalSince1970: t)
    }

    /// Persists the last recording timestamp for widgets to display.
    static func setLastRecordedAt(_ date: Date?) {
        guard let defaults else { return }
        if let date {
            defaults.set(date.timeIntervalSince1970, forKey: Constants.lastRecordedAtKey)
        } else {
            defaults.removeObject(forKey: Constants.lastRecordedAtKey)
        }
    }

    /// Marks that the widget requested the same deep link behavior as `memopad://record`.
    static func setPendingRecordDeepLink(_ pending: Bool) {
        guard let defaults else { return }
        defaults.set(pending, forKey: Constants.pendingRecordDeepLinkKey)
    }

    /// Consumes a pending widget deep link request, if present.
    static func consumePendingRecordDeepLink() -> Bool {
        guard let defaults else { return false }
        let pending = defaults.bool(forKey: Constants.pendingRecordDeepLinkKey)
        guard pending else { return false }
        defaults.set(false, forKey: Constants.pendingRecordDeepLinkKey)
        return true
    }
}
