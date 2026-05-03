import Foundation

/// An app the user can earn time with or spend time on.
struct TrackedApp: Identifiable, Codable, Hashable {
    let id: String          // bundle ID
    var name: String
    var icon: String        // SF Symbol name as placeholder
    var minutesToday: Double
    var isEarnApp: Bool     // true = earn, false = fun

    /// For fun apps: remaining minutes from the user's balance.
    var minutesLeft: Double
}

extension TrackedApp {
    static let defaultEarnApps: [TrackedApp] = [
        TrackedApp(id: "com.amazon.Kindle", name: "Kindle", icon: "book.fill",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
        TrackedApp(id: "com.duolingo.DuolingoMobile", name: "Duolingo", icon: "globe",
                   minutesToday: 0, isEarnApp: true, minutesLeft: 0),
    ]

    static let defaultFunApps: [TrackedApp] = [
        TrackedApp(id: "com.google.ios.youtube", name: "YouTube", icon: "play.rectangle.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.zhiliaoapp.musically", name: "TikTok", icon: "music.note",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
        TrackedApp(id: "com.burbn.instagram", name: "Instagram", icon: "camera.fill",
                   minutesToday: 0, isEarnApp: false, minutesLeft: 0),
    ]
}
