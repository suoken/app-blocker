import SwiftUI

struct RuleListView: View {
    @EnvironmentObject var rulesStore: RulesStore
    @EnvironmentObject var usageStore: UsageStore
    @Binding var selection: UUID?

    private var weekday: Int { Calendar.current.component(.weekday, from: Date()) }

    var body: some View {
        List(selection: $selection) {
            ForEach(rulesStore.rules) { rule in
                row(for: rule)
                    .tag(rule.id)
            }
        }
        .listStyle(.sidebar)
    }

    private func row(for rule: Rule) -> some View {
        let used = usageStore.seconds(forBundleID: rule.bundleIdentifier)
        let limit = TestMode.limitSeconds(fromMinutes: rule.limitMinutes(forWeekday: weekday))
        let progress = limit > 0 ? used / limit : 0
        let active = rule.isActive(onWeekday: weekday)

        return HStack(spacing: 10) {
            AppIconView(path: rule.iconPath, bundleID: rule.bundleIdentifier, size: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(rule.displayName)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                Text(active
                     ? "\(DurationFormat.compact(used)) / \(DurationFormat.compact(limit))"
                     : "Off today")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            Spacer()
            ProgressRingView(progress: active ? progress : 0, lineWidth: 3, size: 18)
                .opacity(active ? 1 : 0.3)
        }
        .padding(.vertical, 2)
    }
}
