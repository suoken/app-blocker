import Foundation

enum TestMode {
    static var enabled: Bool {
        ProcessInfo.processInfo.environment["APPBLOCKER_TESTMODE"] == "1"
    }

    static var secondsPerLimitUnit: Double {
        enabled ? 1 : 60
    }

    static func limitSeconds(fromMinutes minutes: Int) -> TimeInterval {
        TimeInterval(minutes) * secondsPerLimitUnit
    }
}
