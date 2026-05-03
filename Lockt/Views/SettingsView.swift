import SwiftUI

/// Profile tab — user info, lifetime stats, about.
struct ProfileView: View {
    @ObservedObject var session: SessionManager
    @ObservedObject var streakMgr: StreakManager

    @State private var userName: String = ""
    @State private var showSettings = false

    private let persistence = PersistenceManager.shared

    var body: some View {
        List {
            // Avatar & name
            Section {
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Theme.balanceAccent, Theme.balanceAccent.opacity(0.5)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)

                        Text(initials)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }

                    TextField("Your name", text: $userName)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .foregroundColor(Theme.primaryText)
                        .onChange(of: userName) { _, newValue in
                            persistence.userName = newValue
                        }

                    // Member since
                    Text(memberSinceText)
                        .font(.caption)
                        .foregroundColor(Theme.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }

            // Lifetime stats
            Section {
                statRow(icon: "clock.fill", color: Theme.earnButtonText,
                        label: "Total earned", value: "\(Int(session.totalEarnedMinutes)) min")
                statRow(icon: "gamecontroller.fill", color: Theme.balanceAccent,
                        label: "Sessions completed", value: "\(session.completedSessions.count)")
                statRow(icon: "flame.fill", color: .orange,
                        label: "Current streak", value: "\(streakMgr.currentStreak) days")
                statRow(icon: "trophy.fill", color: .yellow,
                        label: "Longest streak", value: "\(streakMgr.longestStreak) days")
                statRow(icon: "gift.fill", color: Theme.balanceAccent,
                        label: "Bonus earned today", value: "+\(streakMgr.bonusMinutes) min")
            } header: {
                Text("Lifetime Stats")
            }
        }
        .navigationTitle("Profile")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(Theme.secondaryText)
                }
            }
        }
        .navigationDestination(isPresented: $showSettings) {
            AppSettingsView()
        }
        .onAppear {
            userName = persistence.userName
        }
    }

    // MARK: - Helpers

    private var initials: String {
        let parts = userName.split(separator: " ")
        if parts.isEmpty { return "?" }
        let first = parts.first.map { String($0.prefix(1)).uppercased() } ?? ""
        let last = parts.count > 1 ? String(parts.last!.prefix(1)).uppercased() : ""
        return first + last
    }

    private var memberSinceText: String {
        if let date = persistence.memberSinceDate {
            let f = DateFormatter()
            f.dateFormat = "MMM yyyy"
            return "Member since \(f.string(from: date))"
        }
        return "Welcome!"
    }

    private func statRow(icon: String, color: Color, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            Text(label)
                .foregroundColor(Theme.primaryText)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(Theme.secondaryText)
        }
    }
}
