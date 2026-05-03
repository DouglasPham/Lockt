import Foundation
import Combine

/// Owns the earn-clock timer, session lifecycle, and delta-based reconciliation.
@MainActor
final class SessionManager: ObservableObject {

    // MARK: - Published State

    @Published var activeSession: AppSession?
    @Published var completedSessions: [AppSession] = []
    @Published var totalEarnedMinutes: Double = 0
    @Published var elapsedSeconds: Int = 0
    @Published var dailyGoalMinutes: Int = 30

    // MARK: - Private

    private var timer: Timer?
    private let persistence = PersistenceManager.shared
    private let screenTime = ScreenTimeManager.shared

    /// Baseline snapshot of screen-time totals taken at session start.
    private var baselineSnapshots: [String: Double] = [:]

    // MARK: - Init (rehydrate from disk)

    init() {
        rehydrate()
    }

    // MARK: - Rehydrate persisted state

    private func rehydrate() {
        completedSessions = persistence.loadSessions()
        totalEarnedMinutes = persistence.totalEarnedMinutes
        baselineSnapshots = persistence.loadBaselineSnapshots()
        dailyGoalMinutes = persistence.dailyGoalMinutes

        if let saved = persistence.loadActiveSession(), saved.isActive {
            activeSession = saved
            // Compute elapsed time since the session was persisted
            elapsedSeconds = Int(Date().timeIntervalSince(saved.startDate))
            startTimer()
        }
    }

    // MARK: - Start Session

    func startSession(appBundleID: String = "com.lockt.earn",
                       appName: String = "Lockt") {
        let session = AppSession(
            appBundleID: appBundleID,
            appName: appName
        )
        activeSession = session
        elapsedSeconds = 0

        // Take baseline from iOS report so we can compute deltas later
        let report = screenTime.pullReport(since: Calendar.current.startOfDay(for: Date()))
        baselineSnapshots = report
        persistence.saveBaselineSnapshots(baselineSnapshots)
        persistence.saveActiveSession(session)

        startTimer()
    }

    // MARK: - Stop Session

    func stopSession() {
        timer?.invalidate()
        timer = nil

        guard var session = activeSession else { return }
        session.endDate = Date()
        session.isActive = false
        session.earnedMinutes = session.durationMinutes
        activeSession = nil

        completedSessions.append(session)
        totalEarnedMinutes += session.earnedMinutes

        persistence.saveActiveSession(nil)
        persistence.saveSessions(completedSessions)
        persistence.totalEarnedMinutes = totalEarnedMinutes
    }

    // MARK: - Timer

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor [weak self] in
                self?.elapsedSeconds += 1
                self?.persistActiveSession()
            }
        }
    }

    /// Persist partial progress every tick so we survive crashes.
    private func persistActiveSession() {
        guard var session = activeSession else { return }
        session.earnedMinutes = Double(elapsedSeconds) / 60.0
        activeSession = session
        persistence.saveActiveSession(session)
    }

    // MARK: - Pause / Resume (App Lifecycle)

    func pauseTimer() {
        timer?.invalidate()
        timer = nil
        persistActiveSession()
    }

    func resumeTimer() {
        guard activeSession != nil else { return }
        // Reconcile any time that passed while backgrounded / locked
        reconcile()
        startTimer()
    }

    // MARK: - Reconcile (Scenario 2 & 3)
    //
    // Pulls the latest iOS Screen Time report, computes a delta against
    // the baseline, and auto-credits any earned minutes.

    func reconcile() {
        let now = Date()
        let sinceDate = persistence.loadLastReconcileDate()
            ?? Calendar.current.startOfDay(for: now)

        let currentReport = screenTime.pullReport(since: sinceDate)

        var deltaMinutes: Double = 0
        for (bundleID, currentTotal) in currentReport {
            let baseline = baselineSnapshots[bundleID] ?? 0
            let diff = currentTotal - baseline
            if diff > 0 {
                deltaMinutes += diff
            }
        }

        if deltaMinutes > 0 {
            totalEarnedMinutes += deltaMinutes
            persistence.totalEarnedMinutes = totalEarnedMinutes
        }

        // Update baseline to current so next reconcile only picks up new deltas
        baselineSnapshots = currentReport
        persistence.saveBaselineSnapshots(baselineSnapshots)
        persistence.saveLastReconcileDate(now)
    }

    // MARK: - Check And Reset (Scenario 3 — cold start after crash/reboot)

    /// Called once on app launch. Detects stale active sessions,
    /// credits any earned time, and clears stale state.
    func checkAndReset() {
        guard let stale = persistence.loadActiveSession(), stale.isActive else { return }

        // Pull iOS report to capture anything that happened
        reconcile()

        // Credit the session's own elapsed time
        let sessionMinutes = Date().timeIntervalSince(stale.startDate) / 60.0

        var closed = stale
        closed.endDate = Date()
        closed.isActive = false
        closed.earnedMinutes = sessionMinutes

        completedSessions.append(closed)
        totalEarnedMinutes += sessionMinutes
        persistence.saveSessions(completedSessions)
        persistence.totalEarnedMinutes = totalEarnedMinutes

        activeSession = nil
        persistence.saveActiveSession(nil)
    }

    // MARK: - Formatting Helper

    var elapsedFormatted: String {
        let h = elapsedSeconds / 3600
        let m = (elapsedSeconds % 3600) / 60
        let s = elapsedSeconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
