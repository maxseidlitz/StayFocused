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

/// Rückkehr in die Aufgabe, nachdem gewarnt wurde
struct Homecoming: Equatable {
    let duringPeek: Bool
}

struct FocusEngine {
    static let gracePeriod: TimeInterval = 0.8   // gegen Flackern beim schnellen ⌘-Tab
    static let saveInterval: TimeInterval = 10
    static let peekDuration: TimeInterval = 120  // "Kurz raus": bewusste Auszeit
    static let longAway: TimeInterval = 300      // ab hier hilft "Willkommen zurück"

    private(set) var current: AppRef?       // vorderste App (nil = neutral)
    private(set) var lastAllowed: String?
    private var awayReasons: Set<AwayReason> = []
    private var foreignSince: TimeInterval?
    private var lastTick: TimeInterval = 0
    private var lastSave: TimeInterval = 0
    private var frontmostID: String?
    private var detourCounted = false
    private var peekUntil: TimeInterval?
    private var awaySince: Date?
    private var homecoming: Homecoming?

    var isAway: Bool { !awayReasons.isEmpty }

    /// Neue Sitzung; Pausen und vorderste App bleiben bekannt
    mutating func begin(allowed: [AppRef], now: TimeInterval) {
        lastTick = now
        lastSave = now
        foreignSince = nil
        lastAllowed = allowed.first?.id
        detourCounted = false
        peekUntil = nil
        homecoming = nil
    }

    /// Sitzung geht nach "Zeit um" weiter; die zuletzt genutzte App bleibt das Ziel
    mutating func resume(allowed: [AppRef], now: TimeInterval) {
        let previous = lastAllowed
        begin(allowed: allowed, now: now)
        lastAllowed = previous ?? lastAllowed
    }

    /// Seit dem letzten Aufruf vergangene Zeit; nil, solange pausiert ist
    mutating func takeElapsed(now: TimeInterval) -> TimeInterval? {
        defer { lastTick = now }
        return isAway ? nil : now - lastTick
    }

    /// Liefert die Abwesenheit, sobald der letzte Pausengrund endet. `date` läuft im Schlaf weiter.
    @discardableResult
    mutating func setAway(_ reason: AwayReason, _ away: Bool, at date: Date = Date()) -> TimeInterval? {
        if away {
            if awayReasons.isEmpty { awaySince = date }
            awayReasons.insert(reason)
            return nil
        }
        awayReasons.remove(reason)
        // Aufwachen ohne "screensDidWake" o. Ä. darf nicht dauerhaft pausieren
        if reason == .lock { awayReasons.removeAll() }
        foreignSince = nil
        guard awayReasons.isEmpty, let since = awaySince else { return nil }
        awaySince = nil
        return max(0, date.timeIntervalSince(since))
    }

    mutating func activate(_ app: AppRef?, frontmostID: String? = nil) {
        current = app
        self.frontmostID = frontmostID ?? app?.id
        foreignSince = nil
    }

    /// Ist eine andere App vorne, als gemeldet wurde?
    func missedSwitch(frontmostID: String?) -> Bool {
        guard let id = frontmostID, let seen = self.frontmostID else { return false }
        return id != seen
    }

    /// Schonfrist neu beginnen
    mutating func restartGrace() {
        foreignSince = nil
    }

    mutating func evaluate(_ session: Session?, now: TimeInterval, warningVisible: Bool) -> Verdict {
        guard let session, !isAway else { return .keep }
        guard let app = current, !session.isAllowed(app.id) else {
            if let app = current { comeBack(to: app, now: now) }
            foreignSince = nil
            return .hide
        }
        if let until = peekUntil {
            if now < until {
                foreignSince = nil
                return .hide
            }
            peekUntil = nil
        }
        let since = foreignSince ?? now
        foreignSince = since
        return now - since >= Self.gracePeriod && !warningVisible ? .warn : .keep
    }

    private mutating func comeBack(to app: AppRef, now: TimeInterval) {
        lastAllowed = app.id
        if detourCounted { homecoming = Homecoming(duringPeek: (peekUntil ?? 0) > now) }
        detourCounted = false
        peekUntil = nil   // zurück in der Aufgabe: Auszeit ist vorbei
    }

    /// Einmal je Abstecher, nach dem gewarnt wurde
    mutating func takeHomecoming() -> Homecoming? {
        defer { homecoming = nil }
        return homecoming
    }

    /// Die App wurde freigegeben: das ist keine Rückkehr
    mutating func cancelDetour() {
        detourCounted = false
    }

    mutating func startPeek(now: TimeInterval) {
        peekUntil = now + Self.peekDuration
        foreignSince = nil
    }

    /// Restzeit der laufenden Auszeit
    func peekRemaining(now: TimeInterval) -> TimeInterval? {
        guard let until = peekUntil, until > now else { return nil }
        return until - now
    }

    /// true nur beim ersten Warnen eines Abstechers; erneutes Einblenden zählt nicht doppelt
    mutating func takeNewDetour() -> Bool {
        defer { detourCounted = true }
        return !detourCounted
    }

    /// true, wenn die laufende Sitzung wieder gespeichert werden soll
    mutating func takeSaveDue(now: TimeInterval) -> Bool {
        guard now - lastSave > Self.saveInterval else { return false }
        lastSave = now
        return true
    }

    /// App für "Zurück zur Aufgabe": zuletzt genutzte oder erste laufende freigegebene, sonst die erste
    func returnTarget(allowed: [AppRef], isRunning: (String) -> Bool) -> String? {
        let allowedIDs = allowed.map(\.id)
        // Eine gerade entzogene App darf nicht zurückgeholt werden
        let ids = [lastAllowed].compactMap { $0 }.filter(allowedIDs.contains) + allowedIDs
        return ids.first(where: isRunning) ?? ids.first
    }
}
