import Foundation
import AppKit
import Combine

@MainActor
final class AppMonitor: ObservableObject {
    private let rulesStore: RulesStore
    private let usageStore: UsageStore
    private let enforcer: Enforcer

    private var timer: Timer?
    private var lastTick: ContinuousClock.Instant?
    private var paused: Bool = false
    private var nsObservers: [NSObjectProtocol] = []
    private var sleepObserver: SleepWakeObserver?
    private var clockObserver: NSObjectProtocol?

    @Published private(set) var lastTickAt: Date = .init()

    init(rulesStore: RulesStore, usageStore: UsageStore, enforcer: Enforcer) {
        self.rulesStore = rulesStore
        self.usageStore = usageStore
        self.enforcer = enforcer
    }

    func start() {
        guard timer == nil else { return }
        lastTick = ContinuousClock.now
        let t = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t

        let nc = NSWorkspace.shared.notificationCenter
        nsObservers.append(nc.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil, queue: .main
        ) { [weak self] note in
            Task { @MainActor in self?.handleDidLaunch(note) }
        })
        nsObservers.append(nc.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification,
            object: nil, queue: .main
        ) { _ in })

        sleepObserver = SleepWakeObserver(
            onSleep: { [weak self] in Task { @MainActor in self?.paused = true } },
            onWake: { [weak self] in
                Task { @MainActor in
                    self?.lastTick = ContinuousClock.now
                    self?.paused = false
                }
            }
        )

        clockObserver = NotificationCenter.default.addObserver(
            forName: .NSSystemClockDidChange,
            object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                _ = self?.usageStore.handleClockChange()
                self?.lastTick = ContinuousClock.now
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        let nc = NSWorkspace.shared.notificationCenter
        for o in nsObservers { nc.removeObserver(o) }
        nsObservers.removeAll()
        if let o = clockObserver { NotificationCenter.default.removeObserver(o) }
        clockObserver = nil
        sleepObserver = nil
    }

    private func tick() {
        guard !paused else {
            lastTick = ContinuousClock.now
            return
        }

        let now = ContinuousClock.now
        var deltaSeconds: TimeInterval = 1.0
        if let last = lastTick {
            let dur = now - last
            deltaSeconds = max(0, min(5.0, durationToSeconds(dur)))
        }
        lastTick = now
        lastTickAt = Date()

        _ = usageStore.handleClockChange()

        let weekday = Calendar.current.component(.weekday, from: Date())
        let runningBundleIDs = Set(NSWorkspace.shared.runningApplications.compactMap { $0.bundleIdentifier })

        for rule in rulesStore.rules {
            guard rule.isActive(onWeekday: weekday) else { continue }
            guard runningBundleIDs.contains(rule.bundleIdentifier) else { continue }
            usageStore.add(deltaSeconds, bundleID: rule.bundleIdentifier)
            enforcer.evaluate(rule: rule, weekday: weekday)
        }
    }

    private func handleDidLaunch(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let bundleID = app.bundleIdentifier,
              let rule = rulesStore.rule(forBundleID: bundleID) else { return }
        let weekday = Calendar.current.component(.weekday, from: Date())
        guard rule.isActive(onWeekday: weekday) else { return }
        enforcer.evaluate(rule: rule, weekday: weekday)
    }

    private func durationToSeconds(_ duration: Duration) -> TimeInterval {
        let comp = duration.components
        return TimeInterval(comp.seconds) + TimeInterval(comp.attoseconds) / 1e18
    }
}
