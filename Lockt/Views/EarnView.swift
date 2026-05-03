import SwiftUI

/// Earn tab — daily goal, base rate, streak bonuses, streak stats.
struct EarnView: View {
    @ObservedObject var session: SessionManager
    @ObservedObject var streakMgr: StreakManager

    private let persistence = PersistenceManager.shared
    @State private var dailyGoal: Int = 30
    @State private var showConfirmAlert = false
    @State private var pendingGoalChoice: Int = 0

    private let goalOptions = [15, 30, 45, 60, 90, 120]

    /// Whether the user has a non-zero balance (pending earnings)
    private var hasPendingBalance: Bool {
        session.totalEarnedMinutes > 0
    }

    var body: some View {
        List {
            // Daily goal
            Section {
                ForEach(goalOptions, id: \.self) { minutes in
                    let selected = dailyGoal == minutes
                    Button {
                        if hasPendingBalance {
                            pendingGoalChoice = minutes
                            showConfirmAlert = true
                        } else {
                            applyGoal(minutes)
                        }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: iconForGoal(minutes))
                                .font(.title3)
                                .foregroundColor(selected ? .white : Theme.earnButtonText)
                                .frame(width: 40, height: 40)
                                .background(selected ? Theme.balanceAccent : Theme.earnButtonBg)
                                .cornerRadius(10)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(labelForGoal(minutes))
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(Theme.primaryText)
                                Text("\(minutes) min / day")
                                    .font(.caption)
                                    .foregroundColor(Theme.secondaryText)
                            }

                            Spacer()

                            if selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.balanceAccent)
                                    .font(.title3)
                            } else {
                                Circle()
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1.5)
                                    .frame(width: 24, height: 24)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            } header: {
                Text("Daily Goal")
            } footer: {
                Text("Earn this many minutes each day to keep your streak.")
                    .font(.caption2)
            }

            // Base rate
            Section {
                HStack(spacing: 14) {
                    Image(systemName: "equal.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Theme.balanceAccent)
                        .cornerRadius(10)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("1 hr earn = 1 hr fun")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.primaryText)
                        Text("Always")
                            .font(.caption)
                            .foregroundColor(Theme.secondaryText)
                    }

                    Spacer()

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Theme.balanceAccent)
                        .font(.title3)
                }
                .padding(.vertical, 4)
            } header: {
                Text("Base Rate")
            }

            // Streak bonuses
            Section {
                ForEach(StreakManager.bonusTiers, id: \.days) { tier in
                    let reached = streakMgr.currentStreak >= tier.days
                    HStack(spacing: 14) {
                        Image(systemName: tier.icon)
                            .font(.title3)
                            .foregroundColor(reached ? .white : Theme.secondaryText)
                            .frame(width: 40, height: 40)
                            .background(reached ? Theme.balanceAccent : Color.gray.opacity(0.12))
                            .cornerRadius(10)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(tier.days)-day streak")
                                .font(.body)
                                .fontWeight(.medium)
                                .foregroundColor(reached ? Theme.primaryText : Theme.secondaryText)
                            Text(tier.label)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(reached ? Theme.balanceAccent : Theme.secondaryText)
                        }

                        Spacer()

                        if reached {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Theme.balanceAccent)
                                .font(.title3)
                        } else {
                            Text("\(tier.days - streakMgr.currentStreak)d left")
                                .font(.caption)
                                .foregroundColor(Theme.secondaryText)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("Streak Bonuses")
            } footer: {
                Text("Hit your daily goal to keep your streak alive.")
                    .font(.caption2)
            }

            // Current streak
            Section {
                HStack(spacing: 12) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("Current streak")
                    Spacer()
                    Text("\(streakMgr.currentStreak) days")
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.primaryText)
                }
                HStack(spacing: 12) {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                    Text("Longest streak")
                    Spacer()
                    Text("\(streakMgr.longestStreak) days")
                        .foregroundColor(Theme.secondaryText)
                }
                HStack(spacing: 12) {
                    Image(systemName: "gift.fill")
                        .foregroundColor(Theme.balanceAccent)
                    Text("Bonus today")
                    Spacer()
                    Text("+\(streakMgr.bonusMinutes) min")
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.balanceAccent)
                }
            } header: {
                Text("Your Streak")
            }

            // Summary
            Section {
                HStack(spacing: 12) {
                    Image(systemName: "book.fill")
                        .foregroundColor(Theme.earnButtonText)
                    Text("Earned today")
                    Spacer()
                    Text("\(Int(session.totalEarnedMinutes)) min")
                        .foregroundColor(Theme.secondaryText)
                }
                HStack(spacing: 12) {
                    Image(systemName: "party.popper.fill")
                        .foregroundColor(Theme.balanceAccent)
                    Text("Fun time available")
                    Spacer()
                    Text("\(Int(session.totalEarnedMinutes) + streakMgr.bonusMinutes) min")
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.balanceAccent)
                }
            } header: {
                Text("Summary")
            }
        }
        .navigationTitle("Earn")
        .onAppear {
            dailyGoal = persistence.dailyGoalMinutes
        }
        .alert("Change Daily Goal?", isPresented: $showConfirmAlert) {
            Button("Change", role: .destructive) {
                applyGoal(pendingGoalChoice)
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("You have pending earnings. Changing your goal now will reset today's progress tracking.")
        }
    }

    private func applyGoal(_ minutes: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            dailyGoal = minutes
            persistence.dailyGoalMinutes = minutes
            session.dailyGoalMinutes = minutes
        }
    }

    private func iconForGoal(_ minutes: Int) -> String {
        switch minutes {
        case ...15:  return "leaf.fill"
        case ...30:  return "figure.walk"
        case ...45:  return "figure.run"
        case ...60:  return "flame.fill"
        case ...90:  return "bolt.fill"
        default:     return "crown.fill"
        }
    }

    private func labelForGoal(_ minutes: Int) -> String {
        switch minutes {
        case ...15:  return "Light"
        case ...30:  return "Moderate"
        case ...45:  return "Steady"
        case ...60:  return "Focused"
        case ...90:  return "Intense"
        default:     return "Beast Mode"
        }
    }
}
