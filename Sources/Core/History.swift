// Speicherung der Sitzungen als JSON-Datei
import Foundation

struct History {
    let url: URL
    private(set) var sessions: [Session] = []

    init(url: URL) {
        self.url = url
        guard let data = try? Data(contentsOf: url) else { return }
        if let list = try? JSONDecoder().decode([Session].self, from: data) {
            sessions = list
        } else {
            keepUnreadableFile()
        }
    }

    mutating func save(_ session: Session) {
        if let i = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[i] = session
        } else {
            sessions.append(session)
        }
        write()
    }

    mutating func delete(_ id: UUID) {
        sessions.removeAll { $0.id == id }
        write()
    }

    /// Unlesbare Datei aufheben statt überschreiben
    private func keepUnreadableFile() {
        let backup = url.appendingPathExtension("defekt-\(Int(Date().timeIntervalSince1970))")
        try? FileManager.default.moveItem(at: url, to: backup)
    }

    private func write() {
        let folder = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? JSONEncoder().encode(sessions).write(to: url, options: .atomic)
    }
}
