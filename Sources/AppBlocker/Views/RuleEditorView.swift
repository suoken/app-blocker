import SwiftUI

struct RuleEditorView: View {
    @Binding var rule: Rule
    var onDelete: (() -> Void)?

    private let weekdayHourBounds = 0...12
    private let weekendHourBounds = 0...24

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                appHeader

                section(title: "Daily Limit") {
                    limitRow(
                        title: "Weekdays",
                        subtitle: "Mon – Fri",
                        minutes: $rule.weekdayLimitMinutes,
                        hourBounds: weekdayHourBounds
                    )
                    Divider().padding(.vertical, 4)
                    limitRow(
                        title: "Weekends",
                        subtitle: "Sat – Sun",
                        minutes: $rule.weekendLimitMinutes,
                        hourBounds: weekendHourBounds
                    )
                }

                section(title: "Active Days") {
                    Text("Limit only enforces on the selected days.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        ForEach(0..<7, id: \.self) { i in
                            DayToggle(
                                label: WeekdayLabels.short[i],
                                full: WeekdayLabels.full[i],
                                isOn: Binding(
                                    get: { rule.perDayActive[i] },
                                    set: { rule.perDayActive[i] = $0 }
                                )
                            )
                        }
                    }
                    HStack(spacing: 8) {
                        Button("All days") { rule.perDayActive = Array(repeating: true, count: 7) }
                        Button("Weekdays only") { rule.perDayActive = [false, true, true, true, true, true, false] }
                        Button("Weekends only") { rule.perDayActive = [true, false, false, false, false, false, true] }
                    }
                    .controlSize(.small)
                    .buttonStyle(.bordered)
                }

                if let onDelete {
                    HStack {
                        Spacer()
                        Button(role: .destructive) {
                            onDelete()
                        } label: {
                            Label("Remove Rule", systemImage: "trash")
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 640, alignment: .leading)
        }
    }

    private var appHeader: some View {
        HStack(spacing: 14) {
            AppIconView(path: rule.iconPath, bundleID: rule.bundleIdentifier, size: 56)
                .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(rule.displayName)
                    .font(.system(size: 20, weight: .semibold))
                Text(rule.bundleIdentifier)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            Spacer()
        }
    }

    private func limitRow(title: String, subtitle: String, minutes: Binding<Int>, hourBounds: ClosedRange<Int>) -> some View {
        let hours = Binding<Int>(
            get: { minutes.wrappedValue / 60 },
            set: { minutes.wrappedValue = $0 * 60 + (minutes.wrappedValue % 60) }
        )
        let mins = Binding<Int>(
            get: { minutes.wrappedValue % 60 },
            set: { minutes.wrappedValue = (minutes.wrappedValue / 60) * 60 + $0 }
        )

        return HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .medium))
                Text(subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 14) {
                HStack(spacing: 6) {
                    Text("\(hours.wrappedValue)h")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .frame(minWidth: 32, alignment: .trailing)
                        .monospacedDigit()
                    Stepper("Hours", value: hours, in: hourBounds)
                        .labelsHidden()
                }
                HStack(spacing: 6) {
                    Text(String(format: "%02dm", mins.wrappedValue))
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .frame(minWidth: 40, alignment: .trailing)
                        .monospacedDigit()
                    Stepper("Minutes", value: mins, in: 0...59, step: 5)
                        .labelsHidden()
                }
            }
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            VStack(alignment: .leading, spacing: 8) { content() }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.secondary.opacity(0.08))
                )
        }
    }
}

private struct DayToggle: View {
    let label: String
    let full: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .frame(width: 32, height: 32)
                .background(
                    Circle().fill(isOn ? Color.accentColor : Color.secondary.opacity(0.18))
                )
                .foregroundStyle(isOn ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
        .help(full)
    }
}
