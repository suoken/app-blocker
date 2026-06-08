import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct AppPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query: String = ""
    @State private var apps: [InstalledApp] = []
    @State private var loading: Bool = true

    let existingBundleIDs: Set<String>
    let onPick: (InstalledApp) -> Void

    private var filtered: [InstalledApp] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return apps }
        return apps.filter {
            $0.displayName.localizedCaseInsensitiveContains(trimmed) ||
            $0.bundleIdentifier.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if loading {
                ProgressView("Scanning installed apps…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filtered) { app in
                    HStack(spacing: 12) {
                        Image(nsImage: app.icon)
                            .resizable()
                            .frame(width: 32, height: 32)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.displayName)
                                .font(.system(size: 13, weight: .medium))
                            Text(app.bundleIdentifier)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        if existingBundleIDs.contains(app.bundleIdentifier) {
                            Text("Added")
                                .font(.system(size: 11))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Color.secondary.opacity(0.15)))
                                .foregroundStyle(.secondary)
                        } else {
                            Button("Add") { pick(app) }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                        }
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        if !existingBundleIDs.contains(app.bundleIdentifier) { pick(app) }
                    }
                }
                .listStyle(.plain)
            }

            Divider()
            footer
        }
        .frame(minWidth: 460, minHeight: 480)
        .onAppear(perform: load)
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Add App to Block")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search by name or bundle ID", text: $query)
                    .textFieldStyle(.plain)
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.secondary.opacity(0.1))
            )
        }
        .padding(16)
    }

    private var footer: some View {
        HStack {
            Text("Can't find your game?")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Button("Choose .app file…") { chooseManually() }
                .controlSize(.small)
            Spacer()
            Text("\(filtered.count) of \(apps.count)")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(12)
    }

    private func load() {
        loading = true
        Task.detached {
            let scanned = InstalledAppsScanner.scan()
            await MainActor.run {
                self.apps = scanned
                self.loading = false
            }
        }
    }

    private func pick(_ app: InstalledApp) {
        onPick(app)
        dismiss()
    }

    private func chooseManually() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.application]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        if panel.runModal() == .OK, let url = panel.url,
           let app = InstalledAppsScanner.makeInstalledApp(url: url) {
            pick(app)
        }
    }
}
