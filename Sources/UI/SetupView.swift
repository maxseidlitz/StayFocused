// Panel ohne laufenden Task: Task, Dauer und erlaubte Apps wählen
import SwiftUI

struct SetupView: View {
    let controller: Controller
    @AppStorage("task") private var task = ""
    @AppStorage("minutes") private var minutes = 25
    @State private var selected: Set<String> = []
    @State private var apps: [AppRef] = []      // gerade geöffnet
    @State private var closed: [AppRef] = []    // früher genutzt oder von Hand gewählt
    @FocusState private var focus: Bool

    private var draft: TaskDraft {
        TaskDraft(task: task, minutes: minutes, open: apps, closed: closed, selected: selected)
    }

    var body: some View {
        taskField
        durationPicker
        appSection
        startButton
        otherAppButton
    }

    private var taskField: some View {
        TextField(loc("What are you working on?", "Woran arbeitest du?", "Ne üzerinde çalışıyorsun?"), text: $task)
            .textFieldStyle(.plain).font(.title3).focused($focus)
            .padding(.horizontal, 14).padding(.vertical, 10)
            .glassEffect(.regular, in: Capsule())
            .onSubmit(start)
    }

    private var durationPicker: some View {
        HStack(spacing: 6) {
            ForEach([25, 45, 60, 90], id: \.self) { m in
                if minutes == m {
                    Button("\(m)") { minutes = m }.buttonStyle(.glassProminent)
                } else {
                    Button("\(m)") { minutes = m }.buttonStyle(.glass)
                }
            }
            Spacer()
            // Text statt value:, sonst zählt eine getippte Dauer erst nach Return
            TextField("", text: Binding(get: { minutes > 0 ? String(minutes) : "" },
                                        set: { minutes = Int($0.filter(\.isNumber).prefix(4)) ?? 0 }))
                .textFieldStyle(.plain).multilineTextAlignment(.trailing).frame(width: 34)
            Text(loc("min", "min", "dk")).foregroundStyle(.secondary)
        }
    }

    private var appSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionCaption(loc("Allowed apps · currently open", "Erlaubte Apps · gerade geöffnet",
                               "İzinli uygulamalar · açık olanlar"))
            AppList(count: apps.count + closed.count + (closed.isEmpty ? 0 : 1), content: AnyView(Group {
                ForEach(apps) { row($0) }
                if !closed.isEmpty {
                    notOpenHeader
                    ForEach(closed) { row($0) }
                }
            }))
        }
    }

    private var notOpenHeader: some View {
        Text(loc("Not open", "Nicht geöffnet", "Açık değil")).font(.caption).foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8).padding(.top, 10)
    }

    private var startButton: some View {
        Button(action: start) { Text(loc("Let’s go", "Los geht’s", "Başla")).frame(maxWidth: .infinity) }
            .buttonStyle(.glassProminent).controlSize(.large).disabled(!draft.isValid)
            .onAppear(perform: load)
    }

    private var otherAppButton: some View {
        Button(loc("Choose another app…", "Andere App wählen…", "Başka uygulama seç…")) {
            guard let app = chooseApp() else { return }
            // Das Panel schließt sich beim Dateidialog, daher die Auswahl merken
            RecentApps.save(RecentApps.adding(app, to: draft.chosen))
            controller.showPanel()
        }
        .buttonStyle(.link).font(.caption)
    }

    private func row(_ app: AppRef) -> some View {
        let on = selected.contains(app.id)
        let symbol = on ? "checkmark.circle.fill" : "circle"
        return AppRow(app: app, symbol: symbol, tint: on ? .accentColor : .secondary) {
            if on { selected.remove(app.id) } else { selected.insert(app.id) }
        }
    }

    private func load() {
        let last = RecentApps.load()
        apps = runningApps()
        closed = RecentApps.notOpen(last, open: apps)
        selected = Set(last.map(\.id))
        focus = true
    }

    private func start() {
        let draft = draft
        guard draft.isValid else { return }
        RecentApps.save(draft.chosen)
        controller.start(task: draft.name, minutes: draft.plannedMinutes, apps: draft.chosen)
    }
}
