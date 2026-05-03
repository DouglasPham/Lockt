import SwiftUI

/// Balance card — olive background, large minute count, progress bar, streak badge.
struct BalanceCard: View {
    let balance: Int
    let earnedToday: Int
    let dailyMax: Int
    let streak: Int
    var bonusMinutes: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("BALANCE")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.balanceAccent)
                    .tracking(1)

                Spacer()

                if streak > 0 {
                    Text("\(streak) day streak")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.streakText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.streakBg)
                        .cornerRadius(12)
                }
            }

            Text("\(balance + bonusMinutes)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(Theme.primaryText)

            HStack(spacing: 4) {
                Text("minutes available")
                    .font(.subheadline)
                    .foregroundColor(Theme.secondaryText)
                if bonusMinutes > 0 {
                    Text("(+\(bonusMinutes) bonus)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.balanceAccent)
                }
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.balanceProgressTrack)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.balanceProgressFill)
                        .frame(width: max(0, geo.size.width * progress), height: 8)
                }
            }
            .frame(height: 8)

            HStack {
                Text("0")
                    .font(.caption2)
                    .foregroundColor(Theme.secondaryText)

                Spacer()

                Text("\(earnedToday) min earned today")
                    .font(.caption2)
                    .foregroundColor(Theme.secondaryText)

                Spacer()

                Text("\(dailyMax)")
                    .font(.caption2)
                    .foregroundColor(Theme.secondaryText)
            }
        }
        .padding(16)
        .background(Theme.balanceBg)
        .cornerRadius(16)
    }

    private var progress: CGFloat {
        guard dailyMax > 0 else { return 0 }
        return min(1.0, CGFloat(earnedToday) / CGFloat(dailyMax))
    }
}
