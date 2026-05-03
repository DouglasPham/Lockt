import Foundation

/// Tracks daily streaks and computes bonus minutes.
/// Base rate is always 1:1 (1 min earn = 1 min fun).
/// Streak bonuses add extra fun minutes on top.
@MainActor
final class StreakManager: ObservableObject {

    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0

    private let persistence = PersistenceManager.shared

    /// Streak bonus tiers.
    static let bonusTiers: [(days: Int, bonusMinutes: Int, icon: String, label: String)] = [
        (3,  10, "flame.fill",        "+10 min bonus"),
        (7,  30, "bolt.fill",         "+30 min bonus"),
        (14, 60, "star.fill",         "+60 min bonus"),
        (30, 120, "crown.fill",       "+120 min bonus"),
    ]

    init() {
        currentStreak = persistence.streak
        longestStreak = persistence.longestStreak
    }

    /// Bonus minutes earned from the current streak.
    var bonusMinutes: Int {
        var bonus = 0
        for tier in Self.bonusTiers {
            if currentStreak >= tier.days {
                bonus = tier.bonusMinutes
            }
        }
        return bonus
    }

    /// The next tier the user hasn't reached yet, or nil if all reached.
    var nextTier: (days: Int, bonusMinutes: Int, icon: String, label: String)? {
        Self.bonusTiers.first { currentStreak < $0.days }
    }

    /// Call at end of day (or on app open) when user met their daily goal.
    func recordDayCompleted() {
        let today = Calendar.current.startOfDay(for: Date())

        if let lastDate = persistence.lastStreakDate {
            let lastDay = Calendar.current.startOfDay(for: lastDate)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if daysBetween == 1 {
                // Consecutive day
                currentStreak += 1
            } else if daysBetween > 1 {
                // Streak broken
                currentStreak = 1
            }
            // daysBetween == 0 means already recorded today, no-op
            if daysBetween == 0 { return }
        } else {
            currentStreak = 1
        }

        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }

        persistence.streak = currentStreak
        persistence.longestStreak = longestStreak
        persistence.lastStreakDate = today
    }

    /// Call when checking if streak is still valid (e.g. on app open).
    func validateStreak() {
        guard let lastDate = persistence.lastStreakDate else { return }
        let today = Calendar.current.startOfDay(for: Date())
        let lastDay = Calendar.current.startOfDay(for: lastDate)
        let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

        if daysBetween > 1 {
            // Missed a day — streak broken
            currentStreak = 0
            persistence.streak = 0
        }
    }
}
