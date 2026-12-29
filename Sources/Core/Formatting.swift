// Texte aus Zeiten und Sitzungen
import Foundation

func clock(_ t: TimeInterval) -> String {
    let s = Int(t.rounded(.up))
    return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
                     : String(format: "%02d:%02d", s / 60, s % 60)
}

func readable(_ t: TimeInterval) -> String {
    let s = Int(t.rounded())
    let sec = loc("s", "s", "sn"), min = loc("min", "min", "dk"), hour = loc("h", "h", "sa")
    if s < 60 { return "\(s) \(sec)" }
    if s < 3600 { return "\(s / 60) \(min) \(s % 60) \(sec)" }
    return "\(s / 3600) \(hour) \(s / 60 % 60) \(min)"
}

/// Titel neben dem Menüleisten-Symbol; lange Namen werden gekürzt
func menuTitle(task: String, remaining: TimeInterval, peek: TimeInterval? = nil) -> String {
    let name = task.count > 30 ? task.prefix(29) + "…" : Substring(task)
    let base = " \(name) · \(clock(remaining))"
    return peek.map { base + " · ☕ \(clock($0))" } ?? base
}

/// Zusammenfassung auf der "Zeit um"-Karte
func doneSummary(_ s: Session) -> String {
    loc("Focus", "Fokus", "Odak") + " \(readable(s.focused)) · "
        + loc("Distracted", "Abgelenkt", "Dağınık") + " \(readable(s.distracted))"
        + parkedList(s.parked ?? [])
}

/// Geparkte Gedanken für die "Zeit um"-Karte, höchstens `limit` Zeilen
func parkedList(_ thoughts: [String], limit: Int = 5) -> String {
    guard !thoughts.isEmpty else { return "" }
    var lines = [loc("Parked thoughts:", "Geparkte Gedanken:", "Park edilen düşünceler:")]
    lines += thoughts.prefix(limit).map { "• \($0)" }
    if thoughts.count > limit { lines.append("+ \(thoughts.count - limit)") }
    return "\n\n" + lines.joined(separator: "\n")
}

/// "2× zurückgefunden"; leer, solange es keine Rückkehr gab
func returnsText(_ count: Int) -> String {
    guard count > 0 else { return "" }
    return "\(count)× " + loc("back on track", "zurückgefunden", "göreve döndün")
}

/// Rückkehren zählen; ältere Einträge kennen nur die Ablenkungen
private func recoverySummary(_ s: Session) -> String {
    guard let returns = s.returns else {
        return " · \(s.distractions)× " + loc("distracted", "abgelenkt", "dağıldın")
    }
    return returns > 0 ? " · " + returnsText(returns) : ""
}

/// Zeile unter dem Task-Namen in der Historie
func historySummary(_ s: Session) -> String {
    let date = s.start.formatted(.dateTime.day().month().year().hour().minute().locale(language.locale))
    let of = loc("\(readable(s.elapsed)) of \(readable(s.planned))",
                 "\(readable(s.elapsed)) von \(readable(s.planned))",
                 "\(readable(s.elapsed)) / \(readable(s.planned))")
    return "\(date) · \(of) · " + loc("Focus", "Fokus", "Odak") + " \(readable(s.focused))"
        + recoverySummary(s) + peekSummary(s)
}

private func peekSummary(_ s: Session) -> String {
    guard let peeks = s.peeks, peeks > 0 else { return "" }
    return " · \(peeks)× " + loc("short break", "kurz raus", "kısa mola")
}
