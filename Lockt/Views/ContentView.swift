import SwiftUI

/// Root tabbed view for Lockt — Home, Earn, Apps, Settings.
struct ContentView: View {
    @StateObject private var session = SessionManager()
    @StateObject private var screenTime = ScreenTimeManager.shared
    @StateObject private var appList = AppListManager()
    @StateObject private var streakMgr = StreakManager()
    @State private var selectedTab: Tab = .home

    enum Tab: Hashable {
        case home, earn, apps, settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(session: session, appList: appList, streakMgr: streakMgr)
            }
                .tag(Tab.home)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }

            NavigationStack {
                EarnView(session: session, streakMgr: streakMgr)
            }
            .tag(Tab.earn)
            .tabItem {
                Image(systemName: "timer")
                Text("Earn")
            }

            NavigationStack {
                AppsView(appList: appList, session: session)
            }
            .tag(Tab.apps)
            .tabItem {
                Image(systemName: "square.grid.2x2.fill")
                Text("Apps")
            }

            NavigationStack {
                ProfileView(session: session, streakMgr: streakMgr)
            }
            .tag(Tab.settings)
            .tabItem {
                Image(systemName: "person.circle.fill")
                Text("Profile")
            }
        }
        .tint(Theme.tabActive)
    }
}
