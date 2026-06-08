import Foundation
import Combine

@MainActor
final class UsageStore: ObservableObject {
    @Published private(set) var record: UsageRecord = UsageRecord()
    private(set) var lastSeenDayKey: String

    private var saveDebounceTask: Task<Void, Never>?

    init() {
        self.record = Storage.readIfExists(UsageRecord.self, from: Storage.usageURL) ?? UsageRecord()
        self.lastSeenDayKey = Self.todayKey()
        var rec = self.record
        rec.pruneOlderThan(days: 30)
        self.record = rec
        scheduleSave()
    }

    static func todayKey() -> String {
        DateFormatter.dayKey.string(from: Date())
    }

    func seconds(forBundleID bundleID: String, dayKey: String? = nil) -> TimeInterval {
        record.seconds(forDay: dayKey ?? Self.todayKey(), bundleID: bundleID)
    }

    func add(_ delta: TimeInterval, bundleID: String) {
        guard delta > 0 else { return }
        let key = Self.todayKey()
        record.add(delta, forDay: key, bundleID: bundleID)
        scheduleSave()
    }

    func handleClockChange() -> Bool {
        let newKey = Self.todayKey()
        if newKey == lastSeenDayKey {
            return false
        }
        if newKey < lastSeenDayKey {
            NSLog("AppBlocker: ignoring backward day-key change %@ -> %@", lastSeenDayKey, newKey)
            lastSeenDayKey = newKey
            return false
        }
        NSLog("AppBlocker: day rolled over %@ -> %@", lastSeenDayKey, newKey)
        lastSeenDayKey = newKey
        return true
    }

    private func scheduleSave() {
        saveDebounceTask?.cancel()
        saveDebounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard let self, !Task.isCancelled else { return }
            Storage.writeAtomically(self.record, to: Storage.usageURL)
        }
    }

    func flushNow() {
        Storage.writeAtomically(record, to: Storage.usageURL)
    }
}
