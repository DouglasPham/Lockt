import SwiftUI

/// Settings page accessed from the gear icon on Home.
struct AppSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            // Appearance
            Section {
                NavigationLink {
                    ThemeSettingsView()
                } label: {
                    settingsRow(icon: "paintbrush.fill", color: Theme.balanceAccent, title: "Theme")
                }

                NavigationLink {
                    LanguageSettingsView()
                } label: {
                    settingsRow(icon: "globe", color: Theme.goalProgressFill, title: "Language")
                }
            } header: {
                Text("Appearance")
            }

            // Legal
            Section {
                NavigationLink {
                    LegalTextView(title: "User Agreement", key: .agreement)
                } label: {
                    settingsRow(icon: "doc.text.fill", color: Theme.balanceAccent, title: "User Agreement")
                }

                NavigationLink {
                    LegalTextView(title: "Privacy Policy", key: .privacy)
                } label: {
                    settingsRow(icon: "hand.raised.fill", color: Theme.goalBonusText, title: "Privacy Policy")
                }

                NavigationLink {
                    LegalTextView(title: "Terms of Service", key: .terms)
                } label: {
                    settingsRow(icon: "doc.plaintext.fill", color: Theme.sectionHeader, title: "Terms of Service")
                }
            } header: {
                Text("Legal")
            }

            // Privacy
            Section {
                NavigationLink {
                    PrivacySettingsView()
                } label: {
                    settingsRow(icon: "lock.shield.fill", color: Theme.streakBg, title: "Privacy Settings")
                }
            } header: {
                Text("Privacy")
            }

            // Support
            Section {
                NavigationLink {
                    HelpSupportView()
                } label: {
                    settingsRow(icon: "questionmark.circle.fill", color: Theme.earnButtonText, title: "Help & Support")
                }
            } header: {
                Text("Support")
            }

            // App info
            Section {
                HStack {
                    Text("Version")
                        .foregroundColor(Theme.primaryText)
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .foregroundColor(Theme.secondaryText)
                }
                HStack(spacing: 12) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(Theme.goalProgressFill)
                    Text("Made with SwiftUI")
                        .foregroundColor(Theme.primaryText)
                    Spacer()
                }
            } header: {
                Text("About")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
    }

    private func settingsRow(icon: String, color: Color, title: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(color)
                .cornerRadius(8)

            Text(title)
                .foregroundColor(Theme.primaryText)
        }
    }
}

// MARK: - Theme Settings

struct ThemeSettingsView: View {
    @AppStorage("appTheme") private var selectedTheme = "System"
    private let themes = ["System", "Light", "Dark"]

    var body: some View {
        List {
            ForEach(themes, id: \.self) { theme in
                Button {
                    selectedTheme = theme
                } label: {
                    HStack {
                        Image(systemName: iconFor(theme))
                            .foregroundColor(Theme.balanceAccent)
                            .frame(width: 28)
                        Text(theme)
                            .foregroundColor(Theme.primaryText)
                        Spacer()
                        if selectedTheme == theme {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.balanceAccent)
                        }
                    }
                }
            }
        }
        .navigationTitle("Theme")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func iconFor(_ theme: String) -> String {
        switch theme {
        case "Light": return "sun.max.fill"
        case "Dark":  return "moon.fill"
        default:      return "gear"
        }
    }
}

// MARK: - Language Settings

struct LanguageSettingsView: View {
    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: "globe")
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("English")
                            .foregroundColor(Theme.primaryText)
                            .fontWeight(.medium)
                        Text("Current language")
                            .font(.caption)
                            .foregroundColor(Theme.secondaryText)
                    }
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.balanceAccent)
                }
            } footer: {
                Text("To change app language, go to Settings → Lockt → Language on your device.")
                    .font(.caption2)
            }
        }
        .navigationTitle("Language")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Legal Text View

enum LegalKey: String {
    case agreement, privacy, terms
}

struct LegalTextView: View {
    let title: String
    let key: LegalKey

    var body: some View {
        ScrollView {
            Text(legalText)
                .font(.subheadline)
                .foregroundColor(Theme.primaryText)
                .padding()
        }
        .background(Theme.pageBg.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var legalText: String {
        switch key {
        case .agreement:
            return """
            User Agreement

            By using Lockt, you agree to use the app responsibly and in accordance with its intended purpose of managing your screen time.

            Lockt tracks your app usage locally on your device to help you earn and spend screen time. We do not collect or transmit your usage data to any external servers.

            You are responsible for maintaining the security of your device. Lockt is provided "as is" without warranties of any kind.

            Last updated: May 2026
            """
        case .privacy:
            return """
            Privacy Policy

            Your privacy matters to us. Lockt is designed with privacy at its core.

            • All usage data is stored locally on your device
            • We do not collect personal information
            • We do not use analytics or tracking services
            • We do not share data with third parties
            • Screen Time data stays on your device

            You can reset all data at any time from your Profile tab.

            Last updated: May 2026
            """
        case .terms:
            return """
            Terms of Service

            1. Acceptance — By using Lockt you accept these terms.

            2. Purpose — Lockt helps you manage screen time by earning minutes on productive apps to spend on entertainment apps.

            3. Data — All data is stored locally. We have no access to your information.

            4. Availability — We strive to keep Lockt running smoothly but do not guarantee uninterrupted service.

            5. Changes — We may update these terms. Continued use implies acceptance of changes.

            6. Limitation — Lockt is not liable for any damages arising from use of the app.

            Last updated: May 2026
            """
        }
    }
}

// MARK: - Privacy Settings

struct PrivacySettingsView: View {
    @AppStorage("analyticsEnabled") private var analytics = false
    @AppStorage("crashReportsEnabled") private var crashReports = true

    var body: some View {
        List {
            Section {
                Toggle(isOn: $analytics) {
                    HStack(spacing: 12) {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        Text("Usage Analytics")
                            .foregroundColor(Theme.primaryText)
                    }
                }
                .tint(Theme.balanceAccent)

                Toggle(isOn: $crashReports) {
                    HStack(spacing: 12) {
                        Image(systemName: "ant.fill")
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        Text("Crash Reports")
                            .foregroundColor(Theme.primaryText)
                    }
                }
                .tint(Theme.balanceAccent)
            } footer: {
                Text("All data stays on your device. These settings are for future use.")
                    .font(.caption2)
            }
        }
        .navigationTitle("Privacy Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Help & Support

struct HelpSupportView: View {
    var body: some View {
        List {
            Section {
                faqRow(q: "How do I earn time?", a: "Use any app in your Earn list. Time spent is tracked and added to your balance.")
                faqRow(q: "How do streaks work?", a: "Hit your daily goal every day. Consecutive days build a streak that gives you bonus minutes.")
                faqRow(q: "Can I change my daily goal?", a: "Yes! Go to the Earn tab and pick a new goal. If you have a balance, you'll be asked to confirm.")
                faqRow(q: "Where is my data stored?", a: "Everything is stored locally on your device. Nothing is sent to any server.")
            } header: {
                Text("FAQ")
            }

            Section {
                HStack(spacing: 12) {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(Theme.balanceAccent)
                        .frame(width: 24)
                    Text("support@lockt.app")
                        .foregroundColor(Theme.primaryText)
                }
            } header: {
                Text("Contact")
            } footer: {
                Text("We typically respond within 24 hours.")
                    .font(.caption2)
            }
        }
        .navigationTitle("Help & Support")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func faqRow(q: String, a: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(q)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.primaryText)
            Text(a)
                .font(.caption)
                .foregroundColor(Theme.secondaryText)
        }
        .padding(.vertical, 4)
    }
}
