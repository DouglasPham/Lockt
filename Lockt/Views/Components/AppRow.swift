import SwiftUI

/// A single row for an earn-app or fun-app.
struct AppRow: View {
    let app: TrackedApp
    var onAction: () -> Void = {}

    var body: some View {
        HStack(spacing: 14) {
            // App icon placeholder
            ZStack {
                Circle()
                    .fill(app.isEarnApp
                          ? Theme.earnButtonBg
                          : Theme.openButtonBg)
                    .frame(width: 48, height: 48)

                Image(systemName: app.icon)
                    .font(.title3)
                    .foregroundColor(app.isEarnApp
                                     ? Theme.earnButtonText
                                     : Theme.openButtonText)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.primaryText)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Theme.secondaryText)
            }

            Spacer()

            Button(action: onAction) {
                Text(app.isEarnApp ? "+ earn" : "open")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(app.isEarnApp
                                     ? Theme.earnButtonText
                                     : Theme.openButtonText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(app.isEarnApp
                                ? Theme.earnButtonBg
                                : Theme.openButtonBg)
                    .cornerRadius(20)
            }
        }
        .padding(.vertical, 6)
    }

    private var subtitle: String {
        if app.isEarnApp {
            return "\(Int(app.minutesToday)) min today"
        } else {
            return "\(Int(app.minutesLeft)) min left"
        }
    }
}
