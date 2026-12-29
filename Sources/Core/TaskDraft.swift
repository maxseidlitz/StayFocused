// Eingaben für einen neuen Task und die zuletzt gewählten Apps
import Foundation

struct TaskDraft {
    static let maxMinutes = 720

    var task: String
    var minutes: Int
    var open: [AppRef]        // gerade geöffnet
    var closed: [AppRef]      // früher genutzt oder von Hand gewählt
    var selected: Set<String>

    var chosen: [AppRef] { (open + closed).filter { selected.contains($0.id) } }
    var name: String { task.trimmingCharacters(in: .whitespaces) }
    var isValid: Bool { !name.isEmpty && minutes > 0 && !chosen.isEmpty }
    var plannedMinutes: Int { min(minutes, Self.maxMinutes) }
}

enum RecentApps {
    private static let key = "apps"

    static func load(from defaults: UserDefaults = .standard) -> [AppRef] {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([AppRef].self, from: $0) } ?? []
    }

    static func save(_ apps: [AppRef], to defaults: UserDefaults = .standard) {
        defaults.set(try? JSONEncoder().encode(apps), forKey: key)
    }

    /// Früher gewählte Apps, die gerade nicht geöffnet sind
    static func notOpen(_ recent: [AppRef], open: [AppRef]) -> [AppRef] {
        recent.filter { r in !open.contains { $0.id == r.id } }
    }

    /// Hängt eine App an, ohne sie doppelt zu führen
    static func adding(_ app: AppRef, to list: [AppRef]) -> [AppRef] {
        list.filter { $0.id != app.id } + [app]
    }
}
