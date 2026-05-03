import SwiftUI

/// Centralized color palette matching the warm, earthy design.
enum Theme {
    // Balance card olive/khaki
    static let balanceBg = Color(red: 0.56, green: 0.54, blue: 0.42).opacity(0.15)
    static let balanceAccent = Color(red: 0.42, green: 0.44, blue: 0.28)
    static let balanceProgressFill = Color(red: 0.42, green: 0.44, blue: 0.28)
    static let balanceProgressTrack = Color(red: 0.42, green: 0.44, blue: 0.28).opacity(0.2)

    // Daily goal card
    static let goalBorder = Color(red: 0.75, green: 0.70, blue: 0.55)
    static let goalBg = Color(red: 0.96, green: 0.94, blue: 0.88)
    static let goalProgressFill = Color(red: 0.72, green: 0.68, blue: 0.50)
    static let goalProgressTrack = Color(red: 0.72, green: 0.68, blue: 0.50).opacity(0.2)
    static let goalBonusText = Color(red: 0.56, green: 0.50, blue: 0.30)

    // Streak badge
    static let streakBg = Color(red: 0.40, green: 0.42, blue: 0.28)
    static let streakText = Color.white

    // Earn button
    static let earnButtonBg = Color(red: 0.42, green: 0.44, blue: 0.28).opacity(0.12)
    static let earnButtonText = Color(red: 0.42, green: 0.44, blue: 0.28)

    // Open button (fun apps)
    static let openButtonBg = Color(red: 0.55, green: 0.55, blue: 0.65).opacity(0.12)
    static let openButtonText = Color(red: 0.45, green: 0.45, blue: 0.55)

    // Section headers
    static let sectionHeader = Color(red: 0.45, green: 0.42, blue: 0.38)

    // Page background
    static let pageBg = Color(red: 0.98, green: 0.97, blue: 0.95)

    // Tab active indicator
    static let tabActive = Color(red: 0.42, green: 0.55, blue: 0.28)

    // Text
    static let primaryText = Color(red: 0.15, green: 0.15, blue: 0.13)
    static let secondaryText = Color(red: 0.50, green: 0.48, blue: 0.44)
}
