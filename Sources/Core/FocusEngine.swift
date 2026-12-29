// Entscheidet, wann Zeit zählt und wann gewarnt wird. Die Uhrzeit kommt von außen (testbar).
import Foundation

/// Gründe, aus denen der Timer pausiert
enum AwayReason: Hashable {
    case sleep, screen, user, lock
}

/// Was mit der Warnung passieren soll
enum Verdict: Equatable {
    case keep   // nichts ändern
    case hide   // Warnung ausblenden
    case warn   // neue Warnung zeigen
}

struct FocusEngine {
    static let gracePeriod: TimeInterval = 0.8   // gegen Flackern beim schnellen ⌘-Tab
    static let saveInterval: TimeInterval = 10

    private(set) var current: AppRef?       // vorderste App (nil = neutral)
    private(set) var lastAllowed: String?
    private var awayReasons: Set<AwayReason> = []
    private var foreignSince: TimeInterval?
    private var lastTick: TimeInterval = 0
    private var lastSave: TimeInterval = 0

    var isAway: Bool { !awayReasons.isEmpty }

    /// Neue Sitzung; Pausen und vorderste App bleiben bekannt
    mutating func begin(allowed: [AppRef], now: TimeInterval) {
        lastTick = now
        lastSave = now
        foreignSince = nil
        lastAllowed = allowed.first?.id
    }

    /// Seit dem letzten Aufruf vergangene Zeit; nil, solange pausiert ist
    mutating func takeElapsed(now: TimeInterval) -> TimeInterval? {
        defer { lastTick = now }
        return isAway ? nil : now - lastTick
    }

    mutating func setAway(_ reason: AwayReason, _ away: Bool) {
        if away {
            awayReasons.insert(reason)
            return
        }
        awayReasons.remove(reason)
        // Aufwachen ohne "screensDidWake" o. Ä. darf nicht dauerhaft pausieren
        if reason == .lock { awayReasons.removeAll() }
        foreignSince = nil
    }

    mutating func activate(_ app: AppRef?) {
        current = app
        foreignSince = nil
    }

    /// Ist eine andere App vorne, als gemeldet wurde?
    func missedSwitch(frontmostID: String?) -> Bool {
        guard let id = frontmostID else { return false }
        return id != (current?.id ?? id)
    }

    /// Schonfrist neu beginnen
    mutating func restartGrace() {
        foreignSince = nil
    }

    mutating func evaluate(_ session: Session?, now: TimeInterval, warningVisible: Bool) -> Verdict {
        guard let session, !isAway else { return .keep }
        guard let app = current, !session.isAllowed(app.id) else {
            if let app = current { lastAllowed = app.id }
            foreignSince = nil
            return .hide
        }
        let since = foreignSince ?? now
        foreignSince = since
        return now - since >= Self.gracePeriod && !warningVisible ? .warn : .keep
    }

    /// true, wenn die laufende Sitzung wieder gespeichert werden soll
    mutating func takeSaveDue(now: TimeInterval) -> Bool {
        guard now - lastSave > Self.saveInterval else { return false }
        lastSave = now
        return true
    }

    /// App für "Zurück zur Aufgabe": zuletzt genutzte oder erste laufende freigegebene, sonst die erste
    func returnTarget(allowed: [AppRef], isRunning: (String) -> Bool) -> String? {
        let ids = [lastAllowed].compactMap { $0 } + allowed.map(\.id)
        return ids.first(where: isRunning) ?? ids.first
    }
}
