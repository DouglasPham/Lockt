import Foundation

extension Date {
    /// Returns a human-readable relative string (e.g. "5 min ago").
    var relativeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
