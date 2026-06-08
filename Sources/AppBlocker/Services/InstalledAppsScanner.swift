import Foundation
import AppKit

enum InstalledAppsScanner {
    static func scan() -> [InstalledApp] {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser
        let roots: [URL] = [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            URL(fileURLWithPath: "/System/Applications", isDirectory: true),
            home.appendingPathComponent("Applications", isDirectory: true)
        ]

        var seen: Set<String> = []
        var found: [InstalledApp] = []

        for root in roots where fm.fileExists(atPath: root.path) {
            let urls = bundleURLs(in: root, maxDepth: 3)
            for url in urls {
                guard let app = makeInstalledApp(url: url) else { continue }
                if seen.insert(app.bundleIdentifier).inserted {
                    found.append(app)
                }
            }
        }

        found.sort { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
        return found
    }

    static func makeInstalledApp(url: URL) -> InstalledApp? {
        guard let bundle = Bundle(url: url),
              let bundleID = bundle.bundleIdentifier else { return nil }
        let name = (bundle.infoDictionary?["CFBundleDisplayName"] as? String)
            ?? (bundle.infoDictionary?["CFBundleName"] as? String)
            ?? url.deletingPathExtension().lastPathComponent
        return InstalledApp(bundleIdentifier: bundleID, displayName: name, bundleURL: url)
    }

    private static func bundleURLs(in root: URL, maxDepth: Int) -> [URL] {
        var results: [URL] = []
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: root,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else { return [] }

        while let url = enumerator.nextObject() as? URL {
            let depth = enumerator.level
            if url.pathExtension == "app" {
                results.append(url)
                enumerator.skipDescendants()
                continue
            }
            if depth >= maxDepth {
                enumerator.skipDescendants()
            }
        }
        return results
    }
}
