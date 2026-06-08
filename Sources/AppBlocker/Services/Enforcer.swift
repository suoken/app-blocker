import Foundation
import AppKit

@MainActor
final class Enforcer {
    private let usageStore: UsageStore
    private let overlay: LimitOverlayController
    private var blockedShownToday: Set<String> = []
    private var lastResetKey: String = UsageStore.todayKey()

    init(usageStore: UsageStore, overlay: LimitOverlayController) {
        self.usageStore = usageStore
        self.overlay = overlay
    }

    func evaluate(rule: Rule, weekday: Int) {
        let todayKey = UsageStore.todayKey()
        if todayKey != lastResetKey {
            blockedShownToday.removeAll()
            lastResetKey = todayKey
        }

        let used = usageStore.seconds(forBundleID: rule.bundleIdentifier)
        let limitMin = rule.limitMinutes(forWeekday: weekday)
        let limitSec = TestMode.limitSeconds(fromMinutes: limitMin)

        guard used >= limitSec else { return }

        let runningInstances = NSRunningApplication.runningApplications(withBundleIdentifier: rule.bundleIdentifier)
        guard !runningInstances.isEmpty else { return }

        if !blockedShownToday.contains(rule.bundleIdentifier) {
            blockedShownToday.insert(rule.bundleIdentifier)
            overlay.show(rule: rule, usedSeconds: used, limitSeconds: limitSec)
        }

        terminate(instances: runningInstances, bundleID: rule.bundleIdentifier)
    }

    private func terminate(instances: [NSRunningApplication], bundleID: String) {
        for app in instances {
            _ = app.terminate()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [bundleID] in
            let survivors = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
            for app in survivors {
                NSLog("AppBlocker: forceTerminate %@ (pid %d)", bundleID, app.processIdentifier)
                _ = app.forceTerminate()
            }
        }
    }
}
