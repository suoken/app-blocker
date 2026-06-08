import Foundation
import Combine

@MainActor
final class RulesStore: ObservableObject {
    @Published private(set) var rules: [Rule] = []

    init() {
        load()
    }

    func load() {
        rules = Storage.readIfExists([Rule].self, from: Storage.rulesURL) ?? []
    }

    func save() {
        Storage.writeAtomically(rules, to: Storage.rulesURL)
    }

    func upsert(_ rule: Rule) {
        if let i = rules.firstIndex(where: { $0.id == rule.id }) {
            rules[i] = rule
        } else if let i = rules.firstIndex(where: { $0.bundleIdentifier == rule.bundleIdentifier }) {
            var copy = rule
            copy.id = rules[i].id
            rules[i] = copy
        } else {
            rules.append(rule)
        }
        save()
    }

    func remove(id: UUID) {
        rules.removeAll { $0.id == id }
        save()
    }

    func rule(forBundleID bundleID: String) -> Rule? {
        rules.first { $0.bundleIdentifier == bundleID }
    }
}
