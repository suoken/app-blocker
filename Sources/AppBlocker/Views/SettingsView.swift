import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var rulesStore: RulesStore
    @EnvironmentObject var usageStore: UsageStore

    @State private var selection: UUID?
    @State private var showPicker: Bool = false
    @State private var showGeneral: Bool = false

    var body: some View {
        NavigationSplitView {
            sidebar
                .navigationSplitViewColumnWidth(min: 240, ideal: 280, max: 360)
        } detail: {
            detail
        }
        .frame(minWidth: 820, minHeight: 540)
        .sheet(isPresented: $showPicker) {
            AppPickerView(
                existingBundleIDs: Set(rulesStore.rules.map { $0.bundleIdentifier })
            ) { app in
                let rule = Rule(
                    bundleIdentifier: app.bundleIdentifier,
                    displayName: app.displayName,
                    iconPath: app.bundleURL.path
                )
                rulesStore.upsert(rule)
                selection = rule.id
            }
        }
        .sheet(isPresented: $showGeneral) {
            GeneralSettingsView { showGeneral = false }
        }
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Tracked Apps")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Spacer()
                Button {
                    showPicker = true
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.plain)
                .help("Add app")
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)
            .padding(.bottom, 6)

            if rulesStore.rules.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "hourglass.bottomhalf.filled")
                        .font(.system(size: 28))
                        .foregroundStyle(.secondary)
                    Text("No apps tracked")
                        .font(.system(size: 13, weight: .medium))
                    Button("Add an app") { showPicker = true }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(20)
            } else {
                RuleListView(selection: $selection)
            }

            Divider()
            Button {
                showGeneral = true
            } label: {
                HStack {
                    Image(systemName: "gearshape")
                    Text("General")
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let id = selection, let idx = rulesStore.rules.firstIndex(where: { $0.id == id }) {
            RuleEditorView(
                rule: Binding(
                    get: { rulesStore.rules[idx] },
                    set: { rulesStore.upsert($0) }
                ),
                onDelete: {
                    let removedID = id
                    selection = nil
                    rulesStore.remove(id: removedID)
                }
            )
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.shield")
                .font(.system(size: 44))
                .foregroundStyle(.secondary.opacity(0.5))
            Text("Select an app to configure its limits")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
            if rulesStore.rules.isEmpty {
                Button("Add Your First App") { showPicker = true }
                    .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct GeneralSettingsView: View {
    var onClose: () -> Void
    @State private var launchAtLogin: Bool = LaunchAtLogin.isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("General")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { onClose() }
                    .keyboardShortcut(.cancelAction)
            }

            Toggle(isOn: Binding(
                get: { launchAtLogin },
                set: {
                    launchAtLogin = $0
                    LaunchAtLogin.setEnabled($0)
                }
            )) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Launch at login")
                    Text("Start AppBlocker automatically when you log in.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Test Mode")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(TestMode.enabled
                     ? "ON — limits are interpreted as seconds for testing."
                     : "OFF — limits are in minutes (production).")
                    .font(.system(size: 12))
                Text("Set APPBLOCKER_TESTMODE=1 in the environment and relaunch to enable.")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.secondary.opacity(0.08))
            )

            Spacer()
        }
        .padding(20)
        .frame(width: 420, height: 320)
    }
}
