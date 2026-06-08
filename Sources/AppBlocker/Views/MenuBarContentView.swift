import SwiftUI

struct MenuBarContentView: View {
    @EnvironmentObject var rulesStore: RulesStore
    @EnvironmentObject var usageStore: UsageStore
    @Environment(\.openWindow) private var openWindow

    private var weekday: Int { Calendar.current.component(.weekday, from: Date()) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            if rulesStore.rules.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(rulesStore.rules) { rule in
                            row(for: rule)
                            if rule.id != rulesStore.rules.last?.id {
                                Divider().padding(.horizontal, 14)
                            }
                        }
                    }
                }
                .frame(maxHeight: 360)
            }

            Divider()

            HStack(spacing: 8) {
                Button {
                    openSettings()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    NSApp.terminate(nil)
                } label: {
                    Label("Quit", systemImage: "power")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .frame(width: 320)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("AppBlocker")
                .font(.system(size: 13, weight: .semibold))
            Text(todayString)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "hourglass")
                .font(.system(size: 28))
                .foregroundStyle(.secondary)
            Text("No apps tracked yet")
                .font(.system(size: 13, weight: .medium))
            Text("Open Settings to add one.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private func row(for rule: Rule) -> some View {
        let used = usageStore.seconds(forBundleID: rule.bundleIdentifier)
        let limitMin = rule.limitMinutes(forWeekday: weekday)
        let limitSec = TestMode.limitSeconds(fromMinutes: limitMin)
        let progress = limitSec > 0 ? used / limitSec : 0
        let active = rule.isActive(onWeekday: weekday)

        return HStack(spacing: 12) {
            AppIconView(path: rule.iconPath, bundleID: rule.bundleIdentifier, size: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(rule.displayName)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                Text(active
                     ? "\(DurationFormat.compact(used)) of \(DurationFormat.compact(limitSec))"
                     : "Off today")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Spacer()
            ProgressRingView(progress: active ? progress : 0, lineWidth: 4, size: 24)
                .opacity(active ? 1 : 0.35)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    private var todayString: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: Date())
    }

    private func openSettings() {
        openWindow(id: "settings")
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            for w in NSApp.windows where w.identifier?.rawValue == "settings" {
                w.makeKeyAndOrderFront(nil)
            }
        }
    }
}
