import SwiftUI

/// Shows cumulative stats and session history.
struct StatsView: View {
    @ObservedObject var session: SessionManager

    var body: some View {
        List {
            Section {
                HStack {
                    Label("Total Earned", systemImage: "clock.fill")
                    Spacer()
                    Text(formattedMinutes(session.totalEarnedMinutes))
                        .fontWeight(.semibold)
                }
            }

            Section("Recent Sessions") {
                if session.completedSessions.isEmpty {
                    Text("No sessions yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(session.completedSessions.reversed()) { s in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.appName)
                                    .font(.headline)
                                Text(s.startDate, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(formattedMinutes(s.earnedMinutes))
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
        .navigationTitle("Stats")
    }

    private func formattedMinutes(_ m: Double) -> String {
        let h = Int(m) / 60
        let min = Int(m) % 60
        if h > 0 {
            return "\(h)h \(min)m"
        }
        return "\(min)m"
    }
}
