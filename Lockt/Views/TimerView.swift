import SwiftUI

/// The earn-clock: a large timer display with start/stop controls.
struct TimerView: View {
    @ObservedObject var session: SessionManager

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Timer ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                    .frame(width: 220, height: 220)

                Circle()
                    .trim(from: 0, to: trimProgress)
                    .stroke(
                        session.activeSession != nil ? Color.green : Color.gray,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 220, height: 220)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: trimProgress)

                VStack(spacing: 4) {
                    Text(session.elapsedFormatted)
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)

                    if session.activeSession != nil {
                        Text("Earning…")
                            .font(.subheadline)
                            .foregroundColor(.green)
                    }
                }
            }

            // Start / Stop button
            Button(action: toggleSession) {
                Text(session.activeSession != nil ? "Stop" : "Start Earning")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 200, height: 54)
                    .background(session.activeSession != nil ? Color.red : Color.green)
                    .cornerRadius(27)
            }

            Spacer()
        }
    }

    private var trimProgress: CGFloat {
        guard session.activeSession != nil else { return 0 }
        // One full lap = 60 seconds
        return CGFloat(session.elapsedSeconds % 60) / 60.0
    }

    private func toggleSession() {
        if session.activeSession != nil {
            session.stopSession()
        } else {
            session.startSession()
        }
    }
}
