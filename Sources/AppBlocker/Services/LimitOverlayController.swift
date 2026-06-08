import Foundation
import AppKit
import SwiftUI

@MainActor
final class LimitOverlayController {
    private var panel: NSPanel?

    func show(rule: Rule, usedSeconds: TimeInterval, limitSeconds: TimeInterval) {
        if let existing = panel {
            existing.close()
            self.panel = nil
        }

        let view = LimitReachedView(
            appName: rule.displayName,
            iconPath: rule.iconPath,
            usedSeconds: usedSeconds,
            limitSeconds: limitSeconds,
            onDismiss: { [weak self] in self?.dismiss() }
        )

        let hosting = NSHostingView(rootView: view)
        hosting.frame = NSRect(x: 0, y: 0, width: 460, height: 280)

        let panel = NSPanel(
            contentRect: hosting.frame,
            styleMask: [.titled, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.contentView = hosting
        panel.center()
        panel.orderFrontRegardless()

        self.panel = panel

        DispatchQueue.main.asyncAfter(deadline: .now() + 12) { [weak self] in
            self?.dismiss()
        }
    }

    func dismiss() {
        panel?.close()
        panel = nil
    }
}
