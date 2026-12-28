// Datenmodell und Speicherung (ohne UI, separat testbar)
import Foundation

struct AppRef: Codable, Hashable, Identifiable {
    var id: String      // Bundle-ID
    var name: String
}

struct AppUsage: Codable, Identifiable {
    var id: String
    var name: String
    var focused: TimeInterval = 0     // Zeit, während die App freigegeben war
    var distracted: TimeInterval = 0  // Zeit, während sie nicht freigegeben war
}

struct Session: Codable, Identifiable {
    var id = UUID()
    var task: String
    var start = Date()
    var planned: TimeInterval
    var elapsed: TimeInterval = 0
    var distractions = 0
    var allowed: [AppRef]
    var usage: [AppUsage] = []

    var remaining: TimeInterval { max(0, planned - elapsed) }
    var focused: TimeInterval { usage.reduce(0) { $0 + $1.focused } }
    var distracted: TimeInterval { usage.reduce(0) { $0 + $1.distracted } }
    func isAllowed(_ bundleID: String) -> Bool { allowed.contains { $0.id == bundleID } }

    /// `app == nil`: neutrale Zeit (dieses Tool, Systemdialoge) zählt nur zur Laufzeit.
    mutating func add(_ seconds: TimeInterval, app: AppRef?) {
        let step = min(max(0, seconds), remaining)
        elapsed += step
        guard let app, step > 0 else { return }
        let i = usage.firstIndex { $0.id == app.id } ?? {
            usage.append(AppUsage(id: app.id, name: app.name))
            return usage.count - 1
        }()
        if isAllowed(app.id) { usage[i].focused += step } else { usage[i].distracted += step }
    }
}

struct History {
    let url: URL
    private(set) var sessions: [Session] = []

    init(url: URL) {
        self.url = url
        guard let data = try? Data(contentsOf: url) else { return }
        if let list = try? JSONDecoder().decode([Session].self, from: data) {
            sessions = list
        } else {
            // Unlesbare Datei aufheben statt überschreiben
            let backup = url.appendingPathExtension("defekt-\(Int(Date().timeIntervalSince1970))")
            try? FileManager.default.moveItem(at: url, to: backup)
        }
    }

    mutating func save(_ session: Session) {
        if let i = sessions.firstIndex(where: { $0.id == session.id }) { sessions[i] = session }
        else { sessions.append(session) }
        write()
    }

    mutating func delete(_ id: UUID) {
        sessions.removeAll { $0.id == id }
        write()
    }

    private func write() {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(sessions).write(to: url, options: .atomic)
    }
}

func clock(_ t: TimeInterval) -> String {
    let s = Int(t.rounded(.up))
    return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
                     : String(format: "%02d:%02d", s / 60, s % 60)
}

func readable(_ t: TimeInterval) -> String {
    let s = Int(t.rounded())
    if s < 60 { return "\(s) s" }
    if s < 3600 { return "\(s / 60) min \(s % 60) s" }
    return "\(s / 3600) h \(s / 60 % 60) min"
}
