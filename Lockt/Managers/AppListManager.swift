import Foundation
import Combine

/// Manages the earn-app and fun-app lists with persistence.
/// Editing is locked once the user has earned any balance today.
@MainActor
final class AppListManager: ObservableObject {

    @Published var earnApps: [TrackedApp]
    @Published var funApps: [TrackedApp]

    private let persistence = PersistenceManager.shared

    /// Available apps the user can pick from (catalog).
    static let catalog: [TrackedApp] = [
        // Productive / earn
        TrackedApp(id: "com.amazon.Kindle", name: "Kindle", icon: "book.fill",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        TrackedApp(id: "com.duolingo.DuolingoMobile", name: "Duolingo", icon: "globe",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        TrackedApp(id: "com.apple.iBooks", name: "Books", icon: "text.book.closed.fill",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        TrackedApp(id: "com.headspace.headspace", name: "Headspace", icon: "brain.head.profile",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        TrackedApp(id: "com.strava", name: "Strava", icon: "figure.run",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        // Fun / leisure
        TrackedApp(id: "com.google.ios.youtube", name: "YouTube", icon: "play.rectangle.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.zhiliaoapp.musically", name: "TikTok", icon: "music.note",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.burbn.instagram", name: "Instagram", icon: "camera.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.atebits.Tweetie2", name: "X (Twitter)", icon: "bubble.left.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.reddit.Reddit", name: "Reddit", icon: "text.bubble.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.toyopagroup.picaboo", name: "Snapchat", icon: "bolt.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
    ]

    init() {
        self.earnApps = persistence.loadEarnApps() ?? TrackedApp.defaultEarnApps
        self.funApps = persistence.loadFunApps() ?? TrackedApp.defaultFunApps
    }

    // MARK: - Lock state

    /// Editing is locked when earned balance > 0 today.
    func isLocked(balance: Double) -> Bool {
        balance > 0
    }

    // MARK: - Earn Apps

    func addEarnApp(_ app: TrackedApp) {
        var a = app
        a.isEarnApp = true
        guard !earnApps.contains(where: { $0.id == a.id }) else { return }
        earnApps.append(a)
        persistence.saveEarnApps(earnApps)
    }

    func removeEarnApp(at offsets: IndexSet) {
        earnApps.remove(atOffsets: offsets)
        persistence.saveEarnApps(earnApps)
    }

    func removeEarnApp(id: String) {
        earnApps.removeAll { $0.id == id }
        persistence.saveEarnApps(earnApps)
    }

    // MARK: - Fun Apps

    func addFunApp(_ app: TrackedApp) {
        var a = app
        a.isEarnApp = false
        guard !funApps.contains(where: { $0.id == a.id }) else { return }
        funApps.append(a)
        persistence.saveFunApps(funApps)
    }

    func removeFunApp(at offsets: IndexSet) {
        funApps.remove(atOffsets: offsets)
        persistence.saveFunApps(funApps)
    }

    func removeFunApp(id: String) {
        funApps.removeAll { $0.id == id }
        persistence.saveFunApps(funApps)
    }

    // MARK: - Available apps not yet added

    func availableEarnApps() -> [TrackedApp] {
        let existingIDs = Set(earnApps.map(\.id))
        return Self.catalog.filter { !existingIDs.contains($0.id) }
    }

    func availableFunApps() -> [TrackedApp] {
        let existingIDs = Set(funApps.map(\.id))
        return Self.catalog.filter { !existingIDs.contains($0.id) }
    }
}
