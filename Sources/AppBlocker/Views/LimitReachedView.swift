import SwiftUI

struct LimitReachedView: View {
    let appName: String
    let iconPath: String?
    let usedSeconds: TimeInterval
    let limitSeconds: TimeInterval
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 14) {
                AppIconView(path: iconPath, size: 56)
                    .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Time's up")
                        .font(.system(size: 22, weight: .semibold))
                    Text("You've reached your limit on \(appName).")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 24) {
                stat(label: "Used today", value: DurationFormat.short(usedSeconds))
                Divider().frame(height: 28)
                stat(label: "Daily limit", value: DurationFormat.short(limitSeconds))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.secondary.opacity(0.08))
            )

            Text("The app is being closed. Come back tomorrow.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button(action: onDismiss) {
                Text("OK")
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .keyboardShortcut(.defaultAction)
            .buttonStyle(.borderedProminent)
            .tint(.accentColor)
        }
        .padding(24)
        .frame(width: 460)
        .background(.regularMaterial)
    }

    private func stat(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
    }
}
