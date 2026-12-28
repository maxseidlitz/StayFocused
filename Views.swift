import SwiftUI

func appIcon(_ bundleID: String) -> NSImage {
    guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
        return NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil)!
    }
    return NSWorkspace.shared.icon(forFile: url.path)
}

private struct AppRow: View {
    let app: AppRef
    let symbol: String
    let tint: Color
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(nsImage: appIcon(app.id)).resizable().frame(width: 22, height: 22)
                Text(app.name).lineLimit(1)
                Spacer()
                Image(systemName: symbol).foregroundStyle(tint)
            }
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(.primary.opacity(hover ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 9))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
    }
}

private struct AppList: View {
    let count: Int
    let content: AnyView
    var body: some View {
        ScrollView { VStack(spacing: 1) { content }.padding(5) }
            .frame(height: min(CGFloat(max(count, 1)) * 33 + 10, 274))
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct PanelView: View {
    @ObservedObject var controller: Controller

    var body: some View {
        VStack(spacing: 14) {
            if let s = controller.session { RunningView(controller: controller, session: s) }
            else { SetupView(controller: controller) }
            Divider()
            HStack {
                Button { controller.showSettings() } label: {
                    Label(loc("Settings", "Einstellungen", "Ayarlar"), systemImage: "gearshape")
                }
                Spacer()
                Button { controller.showHistory() } label: { Image(systemName: "chart.bar.fill") }.help(loc("History", "Historie", "Geçmiş"))
                Button { NSApp.terminate(nil) } label: { Image(systemName: "power") }.help(loc("Quit", "Beenden", "Çıkış"))
            }
            .buttonStyle(.glass)
        }
        .padding(16)
        .frame(width: 320)
        .id(controller.appLanguage)   // alle Texte neu aufbauen
    }
}

struct SettingsView: View {
    @ObservedObject var controller: Controller
    @State private var choice = chosenLanguage

    var body: some View {
        Form {
            Picker(loc("Language", "Sprache", "Dil"), selection: $choice) {
                Text(loc("System", "Systemsprache", "Sistem dili") + " (\(systemLanguage().name))").tag(Language?.none)
                Divider()
                ForEach(Language.allCases, id: \.self) { Text($0.name).tag(Language?.some($0)) }
            }
            Toggle(loc("Launch at login", "Beim Mac-Start öffnen", "Açılışta başlat"), isOn: Binding(
                get: { controller.autostart }, set: { controller.setAutostart($0) }))
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .onChange(of: choice) { _, new in controller.setLanguage(new) }
        .id(controller.appLanguage)
        .frame(width: 420, height: 170)
        .background(.ultraThinMaterial)
    }
}

private struct RunningView: View {
    let controller: Controller
    let session: Session
    @State private var adding = false

    var body: some View {
        ZStack {
            Circle().stroke(.primary.opacity(0.1), lineWidth: 10)
            Circle().trim(from: 0, to: session.remaining / max(session.planned, 1))
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Text(clock(session.remaining)).font(.system(size: 36, weight: .semibold, design: .rounded)).monospacedDigit()
                Text("\(session.distractions)× " + loc("distracted", "abgelenkt", "dağıldın")).font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(width: 160, height: 160)
        .padding(.top, 6)
        Text(session.task).font(.title3.weight(.semibold)).multilineTextAlignment(.center).lineLimit(2)

        VStack(alignment: .leading, spacing: 6) {
            Text(adding ? loc("Allow an app", "App freigeben", "Uygulamaya izin ver") : loc("Allowed", "Freigegeben", "İzin verilenler")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            if adding {
                let others = runningApps().filter { !session.isAllowed($0.id) }
                AppList(count: others.count, content: AnyView(ForEach(others) { app in
                    AppRow(app: app, symbol: "plus.circle", tint: .accentColor) { controller.toggle(app); adding = false }
                }))
            } else {
                AppList(count: session.allowed.count, content: AnyView(ForEach(session.allowed) { app in
                    AppRow(app: app, symbol: "minus.circle", tint: .secondary) { controller.toggle(app) }
                }))
            }
        }
        HStack {
            Button(adding ? loc("Back", "Zurück", "Geri") : loc("Allow app", "App freigeben", "İzin ver")) { adding.toggle() }
            if adding { Button(loc("Other app…", "Andere App…", "Başka uygulama…")) { controller.pickOther() } }
            Spacer()
            Button(loc("End task", "Task beenden", "Görevi bitir")) { controller.stop() }.buttonStyle(.glassProminent).tint(.red)
        }
        .buttonStyle(.glass)
    }
}

private struct SetupView: View {
    let controller: Controller
    @AppStorage("task") private var task = ""
    @AppStorage("minutes") private var minutes = 25
    @State private var selected: Set<String> = []
    @State private var apps: [AppRef] = []      // gerade geöffnet
    @State private var closed: [AppRef] = []    // früher genutzt oder von Hand gewählt
    @FocusState private var focus: Bool

    private var chosen: [AppRef] { (apps + closed).filter { selected.contains($0.id) } }
    private var name: String { task.trimmingCharacters(in: .whitespaces) }
    private var valid: Bool { !name.isEmpty && minutes > 0 && !chosen.isEmpty }

    var body: some View {
        TextField(loc("What are you working on?", "Woran arbeitest du?", "Ne üzerinde çalışıyorsun?"), text: $task)
            .textFieldStyle(.plain).font(.title3).focused($focus)
            .padding(.horizontal, 14).padding(.vertical, 10)
            .glassEffect(.regular, in: Capsule())
            .onSubmit(start)

        HStack(spacing: 6) {
            ForEach([25, 45, 60, 90], id: \.self) { m in
                if minutes == m { Button("\(m)") { minutes = m }.buttonStyle(.glassProminent) }
                else { Button("\(m)") { minutes = m }.buttonStyle(.glass) }
            }
            Spacer()
            TextField("", value: $minutes, format: .number)
                .textFieldStyle(.plain).multilineTextAlignment(.trailing).frame(width: 34)
            Text(loc("min", "min", "dk")).foregroundStyle(.secondary)
        }

        VStack(alignment: .leading, spacing: 6) {
            Text(loc("Allowed apps · currently open", "Erlaubte Apps · gerade geöffnet", "İzinli uygulamalar · açık olanlar")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            AppList(count: apps.count + closed.count + (closed.isEmpty ? 0 : 1), content: AnyView(Group {
                ForEach(apps) { row($0) }
                if !closed.isEmpty {
                    Text(loc("Not open", "Nicht geöffnet", "Açık değil")).font(.caption).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8).padding(.top, 10)
                    ForEach(closed) { row($0) }
                }
            }))
        }

        Button(action: start) { Text(loc("Let’s go", "Los geht’s", "Başla")).frame(maxWidth: .infinity) }
            .buttonStyle(.glassProminent).controlSize(.large).disabled(!valid)
            .onAppear {
                let last = UserDefaults.standard.data(forKey: "apps")
                    .flatMap { try? JSONDecoder().decode([AppRef].self, from: $0) } ?? []
                apps = runningApps()
                closed = last.filter { l in !apps.contains { $0.id == l.id } }
                selected = Set(last.map(\.id))
                focus = true
            }
        Button(loc("Choose another app…", "Andere App wählen…", "Başka uygulama seç…")) {
            guard let app = chooseApp() else { return }
            // Das Panel schließt sich beim Dateidialog, daher die Auswahl merken
            var list = chosen.filter { $0.id != app.id }
            list.append(app)
            UserDefaults.standard.set(try? JSONEncoder().encode(list), forKey: "apps")
            controller.showPanel()
        }
        .buttonStyle(.link).font(.caption)
    }

    private func row(_ app: AppRef) -> some View {
        let on = selected.contains(app.id)
        return AppRow(app: app, symbol: on ? "checkmark.circle.fill" : "circle", tint: on ? .accentColor : .secondary) {
            if on { selected.remove(app.id) } else { selected.insert(app.id) }
        }
    }

    private func start() {
        guard valid else { return }
        UserDefaults.standard.set(try? JSONEncoder().encode(chosen), forKey: "apps")
        controller.start(task: name, minutes: min(minutes, 720), apps: chosen)
    }
}

struct HistoryView: View {
    @ObservedObject var controller: Controller
    @State private var days = 7

    private var sessions: [Session] {
        let from = days == 0 ? .distantPast
            : Calendar.current.date(byAdding: .day, value: 1 - days, to: Calendar.current.startOfDay(for: Date()))!
        return controller.history.sessions.filter { $0.start >= from }.sorted { $0.start > $1.start }
    }

    var body: some View {
        let list = sessions
        VStack(alignment: .leading, spacing: 12) {
            Picker("", selection: $days) {
                Text(loc("Today", "Heute", "Bugün")).tag(1)
                Text(loc("7 days", "7 Tage", "7 gün")).tag(7)
                Text(loc("30 days", "30 Tage", "30 gün")).tag(30)
                Text(loc("All", "Alles", "Tümü")).tag(0)
            }
            .pickerStyle(.segmented).labelsHidden()
            GlassEffectContainer {
                HStack(spacing: 8) {
                    tile(loc("Tasks", "Tasks", "Görevler"), "\(list.count)", .primary)
                    tile(loc("Focus", "Fokus", "Odak"), readable(list.reduce(0) { $0 + $1.focused }), .green)
                    tile(loc("Distracted", "Abgelenkt", "Dağınık"), readable(list.reduce(0) { $0 + $1.distracted }), .red)
                }
            }
            List {
                if list.isEmpty { Text(loc("Nothing in this period yet.", "Noch nichts in diesem Zeitraum.", "Bu dönemde henüz kayıt yok.")).foregroundStyle(.secondary) }
                else {
                    DisclosureGroup(loc("Apps in this period", "Apps im Zeitraum", "Bu dönemdeki uygulamalar")) { rows(totals(list)) }
                    ForEach(list) { s in
                        DisclosureGroup {
                            rows(s.usage)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.task).fontWeight(.semibold)
                                Text(summary(s))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .contextMenu { Button(loc("Delete", "Löschen", "Sil"), role: .destructive) { controller.history.delete(s.id) } }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .padding(16)
        .frame(width: 520, height: 500)
        .background(.ultraThinMaterial)
    }

    private func summary(_ s: Session) -> String {
        let date = s.start.formatted(.dateTime.day().month().year().hour().minute().locale(language.locale))
        let of = loc("\(readable(s.elapsed)) of \(readable(s.planned))",
                     "\(readable(s.elapsed)) von \(readable(s.planned))",
                     "\(readable(s.elapsed)) / \(readable(s.planned))")
        return "\(date) · \(of) · " + loc("Focus", "Fokus", "Odak") + " \(readable(s.focused)) · \(s.distractions)× "
            + loc("distracted", "abgelenkt", "dağıldın")
    }

    private func tile(_ title: String, _ value: String, _ tint: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(.title3, design: .rounded).weight(.semibold)).foregroundStyle(tint)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14))
    }

    private func totals(_ list: [Session]) -> [AppUsage] {
        var sum: [String: AppUsage] = [:]
        for u in list.flatMap(\.usage) {
            var t = sum[u.id] ?? AppUsage(id: u.id, name: u.name)
            t.focused += u.focused
            t.distracted += u.distracted
            sum[u.id] = t
        }
        return Array(sum.values)
    }

    private func rows(_ usage: [AppUsage]) -> some View {
        ForEach(usage.sorted { $0.focused + $0.distracted > $1.focused + $1.distracted }) { u in
            HStack {
                Image(nsImage: appIcon(u.id)).resizable().frame(width: 18, height: 18)
                Text(u.name)
                Spacer()
                if u.focused > 0 { Text(readable(u.focused)).foregroundStyle(.green) }
                if u.distracted > 0 { Text("\(readable(u.distracted)) " + loc("distracted", "abgelenkt", "dağınık")).foregroundStyle(.red) }
            }
        }
    }
}
