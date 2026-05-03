import SwiftUI

@main
struct LocktApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var session = SessionManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(session)
                .onAppear {
                    PersistenceManager.shared.ensureMemberSince()
                }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            handlePhaseTransition(from: oldPhase, to: newPhase)
        }
    }

    // MARK: - App Lifecycle → Scenario 1, 2, 3

    private func handlePhaseTransition(from old: ScenePhase, to new: ScenePhase) {
        switch new {

        // Scenario 1 — screen locks while Lockt is open
        // Pause the earn-clock, persist partial minutes.
        case .inactive:
            session.pauseTimer()

        case .background:
            session.pauseTimer()

        // Scenario 1 (unlock) + Scenario 2 (returning from another app)
        // Pull iOS report, reconcile deltas, resume timer.
        case .active:
            if old == .background || old == .inactive {
                // Scenario 3 — stale session from crash / force-restart
                session.checkAndReset()
                // Scenario 2 — reconcile any screen-time deltas
                session.reconcile()
                session.resumeTimer()
            }

        @unknown default:
            break
        }
    }
}
