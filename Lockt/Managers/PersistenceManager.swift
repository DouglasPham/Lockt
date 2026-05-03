import Foundation

/// Lightweight persistence via UserDefaults (mirrors Zustand + AsyncStorage pattern).
final class PersistenceManager {
    static let shared = PersistenceManager()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Key {
        static let activeSession = "lockt_activeSession"
        static let sessions = "lockt_sessions"
        static let baselineSnapshots = "lockt_baselineSnapshots"
        static let totalEarnedMinutes = "lockt_totalEarnedMinutes"
        static let lastReconcileDate = "lockt_lastReconcileDate"
        static let earnApps = "lockt_earnApps"
        static let funApps = "lockt_funApps"
        static let streak = "lockt_streak"
        static let longestStreak = "lockt_longestStreak"
        static let lastStreakDate = "lockt_lastStreakDate"
        static let dailyGoalMinutes = "lockt_dailyGoalMinutes"
        static let userName = "lockt_userName"
        static let memberSinceDate = "lockt_memberSinceDate"
    }

    // MARK: - Active Session

    func saveActiveSession(_ session: AppSession?) {
        guard let session else {
            defaults.removeObject(forKey: Key.activeSession)
            return
        }
        if let data = try? encoder.encode(session) {
            defaults.set(data, forKey: Key.activeSession)
        }
    }

    func loadActiveSession() -> AppSession? {
        guard let data = defaults.data(forKey: Key.activeSession) else { return nil }
        return try? decoder.decode(AppSession.self, from: data)
    }

    // MARK: - Completed Sessions

    func saveSessions(_ sessions: [AppSession]) {
        if let data = try? encoder.encode(sessions) {
            defaults.set(data, forKey: Key.sessions)
        }
    }

    func loadSessions() -> [AppSession] {
        guard let data = defaults.data(forKey: Key.sessions) else { return [] }
        return (try? decoder.decode([AppSession].self, from: data)) ?? []
    }

    // MARK: - Baseline Snapshots (for delta calculation)

    func saveBaselineSnapshots(_ snapshots: [String: Double]) {
        if let data = try? encoder.encode(snapshots) {
            defaults.set(data, forKey: Key.baselineSnapshots)
        }
    }

    func loadBaselineSnapshots() -> [String: Double] {
        guard let data = defaults.data(forKey: Key.baselineSnapshots) else { return [:] }
        return (try? decoder.decode([String: Double].self, from: data)) ?? [:]
    }

    // MARK: - Earned Minutes

    var totalEarnedMinutes: Double {
        get { defaults.double(forKey: Key.totalEarnedMinutes) }
        set { defaults.set(newValue, forKey: Key.totalEarnedMinutes) }
    }

    // MARK: - Last Reconcile Date

    func saveLastReconcileDate(_ date: Date) {
        defaults.set(date.timeIntervalSince1970, forKey: Key.lastReconcileDate)
    }

    func loadLastReconcileDate() -> Date? {
        let ts = defaults.double(forKey: Key.lastReconcileDate)
        return ts > 0 ? Date(timeIntervalSince1970: ts) : nil
    }

    // MARK: - Earn / Fun App Lists

    func saveEarnApps(_ apps: [TrackedApp]) {
        if let data = try? encoder.encode(apps) {
            defaults.set(data, forKey: Key.earnApps)
        }
    }

    func loadEarnApps() -> [TrackedApp]? {
        guard let data = defaults.data(forKey: Key.earnApps) else { return nil }
        return try? decoder.decode([TrackedApp].self, from: data)
    }

    func saveFunApps(_ apps: [TrackedApp]) {
        if let data = try? encoder.encode(apps) {
            defaults.set(data, forKey: Key.funApps)
        }
    }

    func loadFunApps() -> [TrackedApp]? {
        guard let data = defaults.data(forKey: Key.funApps) else { return nil }
        return try? decoder.decode([TrackedApp].self, from: data)
    }

    // MARK: - Streak

    var streak: Int {
        get { defaults.integer(forKey: Key.streak) }
        set { defaults.set(newValue, forKey: Key.streak) }
    }

    var longestStreak: Int {
        get { defaults.integer(forKey: Key.longestStreak) }
        set { defaults.set(newValue, forKey: Key.longestStreak) }
    }

    var lastStreakDate: Date? {
        get {
            let ts = defaults.double(forKey: Key.lastStreakDate)
            return ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        }
        set {
            if let d = newValue {
                defaults.set(d.timeIntervalSince1970, forKey: Key.lastStreakDate)
            } else {
                defaults.removeObject(forKey: Key.lastStreakDate)
            }
        }
    }

    // MARK: - Daily Goal

    /// Daily earn target in minutes. Default 30.
    var dailyGoalMinutes: Int {
        get {
            let v = defaults.integer(forKey: Key.dailyGoalMinutes)
            return v > 0 ? v : 30
        }
        set { defaults.set(newValue, forKey: Key.dailyGoalMinutes) }
    }

    // MARK: - User Profile

    var userName: String {
        get { defaults.string(forKey: Key.userName) ?? "" }
        set { defaults.set(newValue, forKey: Key.userName) }
    }

    var memberSinceDate: Date? {
        get {
            let ts = defaults.double(forKey: Key.memberSinceDate)
            return ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        }
        set {
            if let d = newValue {
                defaults.set(d.timeIntervalSince1970, forKey: Key.memberSinceDate)
            }
        }
    }

    /// Call once on first launch to stamp the member-since date.
    func ensureMemberSince() {
        if memberSinceDate == nil {
            memberSinceDate = Date()
        }
    }

    // MARK: - Reset

    func clearAll() {
        [Key.activeSession, Key.sessions, Key.baselineSnapshots,
         Key.totalEarnedMinutes, Key.lastReconcileDate,
         Key.earnApps, Key.funApps,
         Key.streak, Key.longestStreak, Key.lastStreakDate,
         Key.dailyGoalMinutes, Key.userName, Key.memberSinceDate].forEach {
            defaults.removeObject(forKey: $0)
        }
    }
}
