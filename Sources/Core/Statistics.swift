// Auswertungen für die Historie
import Foundation

extension Array where Element == Session {
    var totalFocused: TimeInterval { reduce(0) { $0 + $1.focused } }
    var totalDistracted: TimeInterval { reduce(0) { $0 + $1.distracted } }

    /// Sitzungen der letzten `days` Tage (inkl. heute), neueste zuerst. 0 = alle.
    func recent(days: Int, now: Date = Date(), calendar: Calendar = .current) -> [Session] {
        let today = calendar.startOfDay(for: now)
        let from = days == 0 ? .distantPast
            : calendar.date(byAdding: .day, value: 1 - days, to: today) ?? .distantPast
        return filter { $0.start >= from }.sorted { $0.start > $1.start }
    }

    /// Zeit pro App über alle Sitzungen
    var appTotals: [AppUsage] {
        var sum: [String: AppUsage] = [:]
        for u in flatMap(\.usage) {
            var t = sum[u.id] ?? AppUsage(id: u.id, name: u.name)
            t.focused += u.focused
            t.distracted += u.distracted
            sum[u.id] = t
        }
        return [AppUsage](sum.values)
    }
}

extension Array where Element == AppUsage {
    /// Meistgenutzte zuerst
    var byTotalTime: [AppUsage] { sorted { $0.total > $1.total } }
}
