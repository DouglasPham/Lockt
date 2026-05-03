import Foundation

/// Snapshot of iOS Screen Time usage pulled from DeviceActivityReport.
struct UsageSnapshot: Codable {
    let timestamp: Date
    let appBundleID: String
    let appName: String
    let totalMinutes: Double
}
