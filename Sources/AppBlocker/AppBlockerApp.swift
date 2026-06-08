import SwiftUI
import AppKit

@main
struct AppBlockerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView()
                .environmentObject(appDelegate.rulesStore)
                .environmentObject(appDelegate.usageStore)
        } label: {
            Image(systemName: "hourglass")
        }
        .menuBarExtraStyle(.window)

        Window("AppBlocker Settings", id: "settings") {
            SettingsView()
                .environmentObject(appDelegate.rulesStore)
                .environmentObject(appDelegate.usageStore)
        }
        .windowResizability(.contentMinSize)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    let rulesStore = RulesStore()
    let usageStore = UsageStore()
    private var overlay: LimitOverlayController!
    private var enforcer: Enforcer!
    private var monitor: AppMonitor!

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        overlay = LimitOverlayController()
        enforcer = Enforcer(usageStore: usageStore, overlay: overlay)
        monitor = AppMonitor(rulesStore: rulesStore, usageStore: usageStore, enforcer: enforcer)
        monitor.start()

        NSLog("AppBlocker: launched. testMode=%@ rules=%d",
              TestMode.enabled ? "YES" : "NO",
              rulesStore.rules.count)
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor?.stop()
        usageStore.flushNow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
