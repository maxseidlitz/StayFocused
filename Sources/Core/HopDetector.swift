// "Spring-Radar": erkennt hektisches App-Wechseln, solange kein Task läuft
import Foundation

struct HopDetector {
    static let window: TimeInterval = 120
    static let threshold = 8                    // Wechsel innerhalb des Fensters
    static let cooldown: TimeInterval = 30 * 60

    private var switches: [TimeInterval] = []
    private var lastID: String?
    private var mutedUntil: TimeInterval = 0

    /// Meldet eine neue vorderste App; true = jetzt anstupsen
    mutating func record(_ id: String, now: TimeInterval) -> Bool {
        guard id != lastID else { return false }
        let first = lastID == nil
        lastID = id
        guard !first else { return false }
        switches = switches.filter { now - $0 < Self.window } + [now]
        guard switches.count >= Self.threshold, now >= mutedUntil else { return false }
        switches = []
        mutedUntil = now + Self.cooldown
        return true
    }

    /// Nach Pausen oder einem Task von vorne zählen (die Ruhezeit bleibt)
    mutating func reset() {
        switches = []
        lastID = nil
    }
}
