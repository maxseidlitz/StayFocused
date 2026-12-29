// Historie: Zeitraum, Kennzahlen und Sitzungen
import SwiftUI

struct HistoryView: View {
    @ObservedObject var controller: Controller
    @State private var days = 7

    var body: some View {
        let list = controller.history.sessions.recent(days: days)
        VStack(alignment: .leading, spacing: 12) {
            periodPicker
            tiles(list)
            sessionList(list)
        }
        .scrollContentBackground(.hidden)
        .padding(16)
        .frame(width: 520, height: 500)
        .background(.ultraThinMaterial)
    }

    private var periodPicker: some View {
        Picker("", selection: $days) {
            Text(loc("Today", "Heute", "Bugün")).tag(1)
            Text(loc("7 days", "7 Tage", "7 gün")).tag(7)
            Text(loc("30 days", "30 Tage", "30 gün")).tag(30)
            Text(loc("All", "Alles", "Tümü")).tag(0)
        }
        .pickerStyle(.segmented).labelsHidden()
    }

    private func tiles(_ list: [Session]) -> some View {
        GlassEffectContainer {
            HStack(spacing: 8) {
                StatTile(title: loc("Tasks", "Tasks", "Görevler"), value: "\(list.count)", tint: .primary)
                StatTile(title: loc("Focus", "Fokus", "Odak"), value: readable(list.totalFocused), tint: .green)
                StatTile(title: loc("Distracted", "Abgelenkt", "Dağınık"),
                         value: readable(list.totalDistracted), tint: .red)
            }
        }
    }

    private func sessionList(_ list: [Session]) -> some View {
        List {
            if list.isEmpty {
                Text(loc("Nothing in this period yet.", "Noch nichts in diesem Zeitraum.",
                         "Bu dönemde henüz kayıt yok."))
                    .foregroundStyle(.secondary)
            } else {
                DisclosureGroup(loc("Apps in this period", "Apps im Zeitraum", "Bu dönemdeki uygulamalar")) {
                    UsageRows(usage: list.appTotals)
                }
                ForEach(list) { sessionRow($0) }
            }
        }
    }

    private func sessionRow(_ s: Session) -> some View {
        DisclosureGroup {
            UsageRows(usage: s.usage)
            ParkedRows(thoughts: s.parked ?? [])
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(s.task).fontWeight(.semibold)
                Text(historySummary(s))
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .contextMenu {
            // Der laufende Task würde beim nächsten Speichern wieder auftauchen
            if s.id != controller.session?.id {
                Button(loc("Delete", "Löschen", "Sil"), role: .destructive) { controller.history.delete(s.id) }
            }
        }
    }
}
