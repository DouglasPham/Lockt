import SwiftUI

/// Daily goal card — progress toward the goal + bonus info.
struct DailyGoalCard: View {
    let current: Int
    let goal: Int
    let bonus: Int

    private var remaining: Int {
        max(0, goal - current)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Daily goal")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.primaryText)

                Spacer()

                Text("+\(bonus) min bonus")
                    .font(.caption)
                    .foregroundColor(Theme.goalBonusText)
            }

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("\(current)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.primaryText)

                Text("/\(goal) min")
                    .font(.subheadline)
                    .foregroundColor(Theme.secondaryText)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.goalProgressTrack)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.goalProgressFill)
                        .frame(width: max(0, geo.size.width * progress), height: 8)
                }
            }
            .frame(height: 8)

            if remaining > 0 {
                Text("\(remaining) min to go for bonus")
                    .font(.caption)
                    .foregroundColor(Theme.goalBonusText)
            } else {
                Text("Goal reached! Bonus earned 🎉")
                    .font(.caption)
                    .foregroundColor(Theme.balanceAccent)
            }
        }
        .padding(16)
        .background(Theme.goalBg)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.goalBorder, lineWidth: 1)
        )
        .cornerRadius(16)
    }

    private var progress: CGFloat {
        guard goal > 0 else { return 0 }
        return min(1.0, CGFloat(current) / CGFloat(goal))
    }
}
