// Datenmodell (ohne UI, separat testbar)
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

    var total: TimeInterval { focused + distracted }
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
    // Optional, damit ältere history.json-Dateien lesbar bleiben
    var peeks: Int?
    var nextStep: String?
    var parked: [String]?
    var returns: Int? = 0   // nil: Sitzung aus einer älteren Version

    var remaining: TimeInterval { max(0, planned - elapsed) }
    var isFinished: Bool { remaining <= 0 }
    var focused: TimeInterval { usage.reduce(0) { $0 + $1.focused } }
    var distracted: TimeInterval { usage.reduce(0) { $0 + $1.distracted } }
    func isAllowed(_ bundleID: String) -> Bool { allowed.contains { $0.id == bundleID } }

    /// Gibt eine App frei bzw. entzieht die Freigabe.
    mutating func toggleAllowed(_ app: AppRef) {
        if isAllowed(app.id) { allowed.removeAll { $0.id == app.id } } else { allowed.append(app) }
    }

    /// Nach einer Warnung zurück in der Aufgabe
    mutating func recordReturn() {
        returns = (returns ?? 0) + 1
    }

    /// "+10 min": dieselbe Sitzung geht weiter
    mutating func extend(by seconds: TimeInterval) {
        planned += seconds
    }

    /// Zählt eine bewusste Auszeit; ein leerer nächster Schritt überschreibt den alten nicht.
    mutating func recordPeek(nextStep step: String) {
        peeks = (peeks ?? 0) + 1
        noteStep(step)
    }

    /// Der nächste Schritt für die Rückkehr; Leeres überschreibt nichts.
    mutating func noteStep(_ step: String) {
        let trimmed = step.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { nextStep = trimmed }
    }

    /// Merkt sich einen Gedanken für nach dem Task
    mutating func park(_ thought: String) {
        let trimmed = thought.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        parked = (parked ?? []) + [trimmed]
    }

    /// `app == nil`: neutrale Zeit (dieses Tool, Systemdialoge) zählt nur zur Laufzeit.
    mutating func add(_ seconds: TimeInterval, app: AppRef?) {
        let step = min(max(0, seconds), remaining)
        elapsed += step
        guard let app, step > 0 else { return }
        let i = usageIndex(for: app)
        if isAllowed(app.id) { usage[i].focused += step } else { usage[i].distracted += step }
    }

    private mutating func usageIndex(for app: AppRef) -> Int {
        if let i = usage.firstIndex(where: { $0.id == app.id }) { return i }
        usage.append(AppUsage(id: app.id, name: app.name))
        return usage.count - 1
    }
}
