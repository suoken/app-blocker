import Foundation

struct Rule: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var bundleIdentifier: String
    var displayName: String
    var iconPath: String?
    var weekdayLimitMinutes: Int
    var weekendLimitMinutes: Int
    var perDayActive: [Bool]

    init(
        id: UUID = UUID(),
        bundleIdentifier: String,
        displayName: String,
        iconPath: String? = nil,
        weekdayLimitMinutes: Int = 60,
        weekendLimitMinutes: Int = 180,
        perDayActive: [Bool] = Array(repeating: true, count: 7)
    ) {
        self.id = id
        self.bundleIdentifier = bundleIdentifier
        self.displayName = displayName
        self.iconPath = iconPath
        self.weekdayLimitMinutes = weekdayLimitMinutes
        self.weekendLimitMinutes = weekendLimitMinutes
        self.perDayActive = perDayActive.count == 7 ? perDayActive : Array(repeating: true, count: 7)
    }

    func limitMinutes(forWeekday weekday: Int) -> Int {
        let isWeekend = weekday == 1 || weekday == 7
        return isWeekend ? weekendLimitMinutes : weekdayLimitMinutes
    }

    func isActive(onWeekday weekday: Int) -> Bool {
        let index = ((weekday - 1) % 7 + 7) % 7
        return perDayActive[index]
    }
}
