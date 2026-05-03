import Foundation

/// Represents a tracked app-usage session.
struct AppSession: Codable, Identifiable {
    let id: UUID
    var appBundleID: String
    var appName: String
    var startDate: Date
    var endDate: Date?
    var earnedMinutes: Double
    var isActive: Bool

    var durationMinutes: Double {
        let end = endDate ?? Date()
        return end.timeIntervalSince(startDate) / 60.0
    }

    init(
        id: UUID = UUID(),
        appBundleID: String,
        appName: String,
        startDate: Date = Date(),
        endDate: Date? = nil,
        earnedMinutes: Double = 0,
        isActive: Bool = true
    ) {
        self.id = id
        self.appBundleID = appBundleID
        self.appName = appName
        self.startDate = startDate
        self.endDate = endDate
        self.earnedMinutes = earnedMinutes
        self.isActive = isActive
    }
}
