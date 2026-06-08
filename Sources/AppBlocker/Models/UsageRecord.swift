import Foundation

struct UsageRecord: Codable {
    var days: [String: [String: TimeInterval]]

    init(days: [String: [String: TimeInterval]] = [:]) {
        self.days = days
    }

    func seconds(forDay dayKey: String, bundleID: String) -> TimeInterval {
        days[dayKey]?[bundleID] ?? 0
    }

    mutating func add(_ delta: TimeInterval, forDay dayKey: String, bundleID: String) {
        var byBundle = days[dayKey] ?? [:]
        byBundle[bundleID] = (byBundle[bundleID] ?? 0) + delta
        days[dayKey] = byBundle
    }

    mutating func pruneOlderThan(days keep: Int, today: Date = Date()) {
        let formatter = DateFormatter.dayKey
        guard let cutoff = Calendar.current.date(byAdding: .day, value: -keep, to: today) else { return }
        let cutoffKey = formatter.string(from: cutoff)
        days = days.filter { $0.key >= cutoffKey }
    }
}

extension DateFormatter {
    static let dayKey: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        return f
    }()
}
