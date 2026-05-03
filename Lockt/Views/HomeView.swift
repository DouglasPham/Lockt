import SwiftUI

/// Main home screen matching the design: greeting, balance, goal, earn apps, fun apps.
struct HomeView: View {
    @ObservedObject var session: SessionManager
    @ObservedObject var appList: AppListManager
    @ObservedObject var streakMgr: StreakManager

    /// Preview state toggle
    @State private var previewState: PreviewState = .partial

    enum PreviewState: String, CaseIterable {
        case empty = "Empty"
        case partial = "Partial"
        case goalHit = "Goal hit"
        case full = "Full"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Debug state switcher (top pills)
                debugStatePicker

                // Greeting
                greetingSection

                // Balance card
                BalanceCard(
                    balance: balanceMinutes,
                    earnedToday: earnedToday,
                    dailyMax: session.dailyGoalMinutes,
                    streak: streak,
                    bonusMinutes: streakMgr.bonusMinutes
                )

                // Daily goal card
                DailyGoalCard(
                    current: earnedToday,
                    goal: session.dailyGoalMinutes,
                    bonus: streakMgr.bonusMinutes
                )

                // Earn apps section
                earnAppsSection

                // Fun apps section
                funAppsSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .background(Theme.pageBg.ignoresSafeArea())
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(greetingText)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Theme.primaryText)

            Text(dateString)
                .font(.subheadline)
                .foregroundColor(Theme.secondaryText)
        }
    }

    // MARK: - Earn Apps

    private var earnAppsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("EARN APPS")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Theme.sectionHeader)
                .tracking(1)

            ForEach(earnApps) { app in
                AppRow(app: app) {
                    session.startSession(appBundleID: app.id, appName: app.name)
                }
                if app.id != earnApps.last?.id {
                    Divider().foregroundColor(Theme.pageBg)
                }
            }
        }
    }

    // MARK: - Fun Apps

    private var funAppsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("FUN APPS")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Theme.sectionHeader)
                .tracking(1)

            ForEach(funApps) { app in
                AppRow(app: app) {
                    // Opening a fun app would deduct from balance
                }
                if app.id != funApps.last?.id {
                    Divider().foregroundColor(Theme.pageBg)
                }
            }
        }
    }

    // MARK: - Debug State Picker

    private var debugStatePicker: some View {
        HStack(spacing: 8) {
            ForEach(PreviewState.allCases, id: \.self) { state in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        previewState = state
                    }
                } label: {
                    Text(state.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(previewState == state ? .white : Theme.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(previewState == state ? Color.black.opacity(0.8) : Color.gray.opacity(0.12))
                        .cornerRadius(16)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Computed Data (driven by previewState for demo, session for real)

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: Date())
    }

    private var balanceMinutes: Int {
        switch previewState {
        case .empty:   return 0
        case .partial: return 20
        case .goalHit: return 30
        case .full:    return 90
        }
    }

    private var earnedToday: Int {
        switch previewState {
        case .empty:   return 0
        case .partial: return 20
        case .goalHit: return 30
        case .full:    return 90
        }
    }

    private var streak: Int {
        switch previewState {
        case .empty:   return 0
        case .partial: return 3
        case .goalHit: return 4
        case .full:    return 7
        }
    }

    private var earnApps: [TrackedApp] {
        var apps = appList.earnApps
        switch previewState {
        case .empty:
            break
        case .partial:
            for i in apps.indices {
                apps[i].minutesToday = i == 0 ? 15 : 5
            }
        case .goalHit:
            for i in apps.indices {
                apps[i].minutesToday = i == 0 ? 20 : 10
            }
        case .full:
            for i in apps.indices {
                apps[i].minutesToday = i == 0 ? 50 : 40
            }
        }
        return apps
    }

    private var funApps: [TrackedApp] {
        let bal = balanceMinutes
        return appList.funApps.map { app in
            var a = app
            a.minutesLeft = Double(bal)
            return a
        }
    }
}
