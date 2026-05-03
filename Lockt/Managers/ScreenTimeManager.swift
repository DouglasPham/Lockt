import Foundation
import DeviceActivity
import ManagedSettings
import FamilyControls

/// Pulls iOS Screen Time reports and produces UsageSnapshots.
/// Requires the Screen Time entitlement + user authorization via FamilyControls.
@MainActor
final class ScreenTimeManager: ObservableObject {
    static let shared = ScreenTimeManager()

    @Published var isAuthorized = false

    private let center = AuthorizationCenter.shared

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            try await center.requestAuthorization(for: .individual)
            isAuthorized = true
        } catch {
            print("[ScreenTimeManager] Authorization failed: \(error)")
            isAuthorized = false
        }
    }

    // MARK: - Pull Report (simulated until DeviceActivityReport extension is wired)

    /// Returns a dictionary of [bundleID: totalMinutes] from the iOS report
    /// covering `since` → now.
    ///
    /// In production this queries DeviceActivityReport data via an App Extension.
    /// For now, we provide a stub that reads from persisted snapshots
    /// so the rest of the pipeline (delta, reconcile) works end-to-end.
    func pullReport(since: Date) -> [String: Double] {
        // TODO: Replace with real DeviceActivityReport extension data.
        // The extension writes JSON into a shared App Group container;
        // this method reads that file.
        let fileURL = sharedContainerURL()?.appendingPathComponent("screen_time_report.json")

        guard let url = fileURL,
              FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let report = try? JSONDecoder().decode([String: Double].self, from: data) else {
            return [:]
        }
        return report
    }

    /// Builds an array of UsageSnapshots from the raw report dictionary.
    func pullSnapshots(since: Date) -> [UsageSnapshot] {
        let report = pullReport(since: since)
        let now = Date()
        return report.map { bundleID, minutes in
            UsageSnapshot(
                timestamp: now,
                appBundleID: bundleID,
                appName: bundleID.components(separatedBy: ".").last ?? bundleID,
                totalMinutes: minutes
            )
        }
    }

    // MARK: - Shared App Group Container

    private func sharedContainerURL() -> URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.lockt.shared"
        )
    }
}
