import Foundation
import AppKit
import SwiftUI

enum DurationFormat {
    static func short(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded()))
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 { return String(format: "%dh %02dm", h, m) }
        if m > 0 { return String(format: "%dm %02ds", m, sec) }
        return String(format: "%ds", sec)
    }

    static func compact(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded()))
        let h = s / 3600
        let m = (s % 3600) / 60
        if h > 0 { return String(format: "%d:%02d", h, m) }
        return String(format: "%dm", m)
    }
}

struct AppIconView: View {
    let path: String?
    let bundleID: String?
    let size: CGFloat

    init(path: String?, bundleID: String? = nil, size: CGFloat = 28) {
        self.path = path
        self.bundleID = bundleID
        self.size = size
    }

    var body: some View {
        Group {
            if let img = loadImage() {
                Image(nsImage: img)
                    .resizable()
                    .interpolation(.high)
            } else {
                Image(systemName: "app.dashed")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.secondary)
                    .padding(4)
            }
        }
        .frame(width: size, height: size)
    }

    private func loadImage() -> NSImage? {
        if let path, FileManager.default.fileExists(atPath: path) {
            return NSWorkspace.shared.icon(forFile: path)
        }
        if let bundleID, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            return NSWorkspace.shared.icon(forFile: url.path)
        }
        return nil
    }
}

enum WeekdayLabels {
    static let short = ["S", "M", "T", "W", "T", "F", "S"]
    static let full = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
}
