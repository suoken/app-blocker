import Foundation

enum Storage {
    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = base.appendingPathComponent("AppBlocker", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static var rulesURL: URL { directory.appendingPathComponent("rules.json") }
    static var usageURL: URL { directory.appendingPathComponent("usage.json") }

    static func writeAtomically<T: Encodable>(_ value: T, to url: URL) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            let data = try encoder.encode(value)
            try data.write(to: url, options: .atomic)
        } catch {
            NSLog("AppBlocker: failed to write %@: %@", url.lastPathComponent, error.localizedDescription)
        }
    }

    static func readIfExists<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            NSLog("AppBlocker: failed to read %@: %@", url.lastPathComponent, error.localizedDescription)
            return nil
        }
    }
}
