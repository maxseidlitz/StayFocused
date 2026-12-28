import AppKit
import ServiceManagement
import SwiftUI

// Systemprozesse, die weder warnen noch als App-Zeit zählen
let neutralApps: Set<String> = [
    "com.apple.loginwindow", "com.apple.SecurityAgent", "com.apple.coreservices.uiagent",
    "com.apple.UserNotificationCenter", "com.apple.accessibility.universalAccessAuthAgent",
    "com.apple.Spotlight",
]

#if !SCREENSHOTS   // Tests/Screenshots.swift bringt einen eigenen Start mit
@main
enum Main {
    static func main() {
        let app = NSApplication.shared
        let controller = Controller()
        app.delegate = controller
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
#endif

final class Controller: NSObject, NSApplicationDelegate, NSPopoverDelegate, NSWindowDelegate, ObservableObject {
    @Published var history = History(url: FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("StayFocused/history.json"))
    @Published var session: Session?
    @Published var autostart = SMAppService.mainApp.status == .enabled
    @Published private(set) var appLanguage = language
    private let popover = NSPopover()
    private var clickMonitor: Any?

    private var statusItem: NSStatusItem!
    private var timer: Timer?
    private var lastTick = 0.0
    private var lastSave = 0.0
    private var current: AppRef?          // vorderste App (nil = neutral)
    private var lastAllowed: String?
    private var awayReasons: Set<String> = []
    private var foreignSince: Double?
    private var activity: NSObjectProtocol?
    private let overlay = Overlay()
    private var historyWindow: NSWindow?
    private var settingsWindow: NSWindow?

    private var now: Double { ProcessInfo.processInfo.systemUptime }

    func applicationDidFinishLaunching(_ note: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePanel)
        statusItem.button?.imagePosition = .imageLeading
        popover.behavior = .transient
        popover.delegate = self
        installEditMenu()
        updateTitle()

        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] n in
            self?.switched(to: n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
        }
        // Schlaf, gesperrter Bildschirm, Benutzerwechsel: Timer pausiert
        let distributed = DistributedNotificationCenter.default()
        for (center, begin, end, key) in [
            (ws, NSWorkspace.willSleepNotification, NSWorkspace.didWakeNotification, "sleep"),
            (ws, NSWorkspace.screensDidSleepNotification, NSWorkspace.screensDidWakeNotification, "screen"),
            (ws, NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.sessionDidBecomeActiveNotification, "user"),
            (distributed as NotificationCenter, Notification.Name("com.apple.screenIsLocked"), Notification.Name("com.apple.screenIsUnlocked"), "lock"),
        ] {
            center.addObserver(forName: begin, object: nil, queue: .main) { [weak self] _ in self?.away(key, true) }
            center.addObserver(forName: end, object: nil, queue: .main) { [weak self] _ in self?.away(key, false) }
        }
        // Autostart einmalig einschalten; danach gilt der Schalter im Panel.
        // Nur aus "Programme": von der DMG aus gestartet zeigte das Anmeldeobjekt ins Leere.
        if Bundle.main.bundlePath.hasPrefix("/Applications/"), !UserDefaults.standard.bool(forKey: "autostartSet") {
            setAutostart(true)
            UserDefaults.standard.set(true, forKey: "autostartSet")
        }
        if !UserDefaults.standard.bool(forKey: "welcomed") {
            UserDefaults.standard.set(true, forKey: "welcomed")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.showPanel() }
        }
    }

    // Doppelklick auf die App in "Programme"
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPanel()
        return false
    }

    func setAutostart(_ on: Bool) {
        do { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } }
        catch { NSLog("Autostart: \(error)") }
        autostart = SMAppService.mainApp.status == .enabled
    }

    func setLanguage(_ choice: Language?) {
        UserDefaults.standard.set(choice?.rawValue, forKey: "language")   // nil löscht die Wahl
        language = choice ?? systemLanguage()
        appLanguage = language
        installEditMenu()
        historyWindow?.close()
        settingsWindow?.title = loc("Settings", "Einstellungen", "Ayarlar")
        overlay.hide()   // erscheint beim nächsten Tick in der neuen Sprache
        updateTitle()
    }

    func applicationWillTerminate(_ note: Notification) { stop() }

    // Ohne Hauptmenü funktionieren ⌘C/⌘V/⌘A im Textfeld nicht
    private func installEditMenu() {
        let main = NSMenu(), item = NSMenuItem(), edit = NSMenu(title: loc("Edit", "Bearbeiten", "Düzen"))
        edit.addItem(withTitle: loc("Cut", "Ausschneiden", "Kes"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: loc("Copy", "Kopieren", "Kopyala"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: loc("Paste", "Einsetzen", "Yapıştır"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: loc("Select All", "Alles auswählen", "Tümünü Seç"), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        edit.addItem(withTitle: loc("Close", "Schließen", "Kapat"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        item.submenu = edit
        main.addItem(item)
        NSApp.mainMenu = main
    }

    // MARK: Sitzung

    func start(task: String, minutes: Int, apps: [AppRef]) {
        stop()
        overlay.hide()
        popover.performClose(nil)
        session = Session(task: task, planned: Double(minutes * 60), allowed: apps)
        lastTick = now
        lastSave = now
        foreignSince = nil
        lastAllowed = apps.first?.id
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Task running")
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        goBack()
        switched(to: NSWorkspace.shared.frontmostApplication)
    }

    // Beim Start und bei "Zurück zur Aufgabe" alles ausblenden, was nicht zum Task gehört (wie ⌘H, braucht keine Berechtigung)
    private func hideOthers() {
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            guard let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier,
                  session?.isAllowed(id) == false else { continue }
            app.hide()
        }
    }

    func stop() {
        accrue()
        guard let s = session else { return }
        history.save(s)
        session = nil
        timer?.invalidate()
        timer = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
        overlay.hide()
        updateTitle()
    }

    private func accrue() {
        let t = now
        if awayReasons.isEmpty { session?.add(t - lastTick, app: current) }
        lastTick = t
    }

    private func away(_ key: String, _ isAway: Bool) {
        accrue()
        if isAway { awayReasons.insert(key); overlay.hide() }
        else {
            awayReasons.remove(key)
            // Aufwachen ohne "screensDidWake" o. Ä. darf nicht dauerhaft pausieren
            if key == "lock" { awayReasons.removeAll() }
            foreignSince = nil
        }
    }

    private func switched(to app: NSRunningApplication?) {
        accrue()
        if let app, let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier, !neutralApps.contains(id) {
            current = AppRef(id: id, name: app.localizedName ?? id)
        } else {
            current = nil
        }
        foreignSince = nil
        evaluate()
        updateTitle()
    }

    private func tick() {
        // Falls eine Aktivierungs-Meldung ausbleibt
        let front = NSWorkspace.shared.frontmostApplication
        if let id = front?.bundleIdentifier, id != (current?.id ?? id) { switched(to: front) }
        accrue()
        guard let s = session else { return }
        if s.remaining <= 0 {
            let task = s.task, summary = loc("Focus", "Fokus", "Odak") + " \(readable(s.focused)) · " + loc("Distracted", "Abgelenkt", "Dağınık") + " \(readable(s.distracted))"
            stop()
            NSSound(named: "Glass")?.play()
            overlay.showDone(task: task, summary: summary, onNew: { [weak self] in self?.overlay.hide(); self?.showPanel() })
            return
        }
        if now - lastSave > 10 { history.save(s); lastSave = now }
        evaluate()
        updateTitle()
    }

    /// Warnung ein- oder ausblenden
    private func evaluate() {
        guard let s = session, awayReasons.isEmpty else { return }
        guard let app = current, !s.isAllowed(app.id) else {
            if let app = current { lastAllowed = app.id }
            foreignSince = nil
            overlay.hide()
            return
        }
        let since = foreignSince ?? now
        foreignSince = since
        // kurze Schonfrist gegen Flackern beim schnellen ⌘-Tab
        guard now - since >= 0.8, !overlay.isVisible else { return }
        session?.distractions += 1
        NSSound(named: "Funk")?.play()
        overlay.showWarning(task: s.task, onBack: { [weak self] in self?.goBack() })
    }

    func goBack() {
        guard let s = session else { return }
        hideOthers()
        let ids = [lastAllowed].compactMap { $0 } + s.allowed.map(\.id)
        let running = ids.first { !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty }
        guard let id = running ?? ids.first,
              let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
    }

    // MARK: Menüleiste

    private func updateTitle() {
        guard let button = statusItem?.button else { return }
        let symbol = session != nil && overlay.isVisible ? "exclamationmark.triangle.fill" : "target"
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "StayFocused")
        if let s = session {
            let name = s.task.count > 30 ? s.task.prefix(29) + "…" : Substring(s.task)
            button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
            button.title = " \(name) · \(clock(s.remaining))"
        } else {
            button.title = ""
        }
    }

    @objc private func togglePanel() {
        if popover.isShown { popover.performClose(nil) } else { showPanel() }
    }

    func showPanel() {
        guard let button = statusItem.button, !popover.isShown else { return }
        accrue()
        let host = NSHostingController(rootView: PanelView(controller: self))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        // Nur ohne laufenden Task aktivieren (Tippen); sonst bliebe die Warnung weg
        if session == nil { NSApp.activate(ignoringOtherApps: true) }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        host.view.window?.level = .popUpMenu   // über dem Warn-Overlay
        host.view.window?.makeKey()
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.popover.performClose(nil)
        }
    }

    func popoverDidClose(_ notification: Notification) {
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
        popover.contentViewController = nil
    }

    func toggle(_ app: AppRef) {
        accrue()
        guard var s = session else { return }
        if s.isAllowed(app.id) { s.allowed.removeAll { $0.id == app.id } }
        else { s.allowed.append(app) }
        session = s
        history.save(s)
        foreignSince = nil
        overlay.hide()
        evaluate()
        updateTitle()
    }

    func pickOther() {
        popover.performClose(nil)
        guard let app = chooseApp(), session?.isAllowed(app.id) == false else { return }
        toggle(app)
    }

    // MARK: Fenster

    func showHistory() {
        popover.performClose(nil)
        accrue()
        if let session { history.save(session) }
        historyWindow?.close()
        historyWindow = openWindow(loc("History", "Historie", "Geçmiş"), HistoryView(controller: self))
    }

    func showSettings() {
        popover.performClose(nil)
        settingsWindow?.close()
        settingsWindow = openWindow(loc("Settings", "Einstellungen", "Ayarlar"), SettingsView(controller: self))
    }

    private func openWindow(_ title: String, _ view: some View) -> NSWindow {
        let w = NSWindow(contentViewController: NSHostingController(rootView: view))
        w.title = title
        w.styleMask = [.titled, .closable, .fullSizeContentView]
        w.titlebarAppearsTransparent = true
        w.isOpaque = false
        w.backgroundColor = .clear
        w.isReleasedWhenClosed = false
        w.collectionBehavior = [.moveToActiveSpace]
        w.delegate = self
        w.center()
        NSApp.activate(ignoringOtherApps: true)
        w.makeKeyAndOrderFront(nil)
        return w
    }

    // Fokus an die vorherige App zurückgeben, außer es ist noch ein Fenster offen
    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            if ![self.historyWindow, self.settingsWindow].contains(where: { $0?.isVisible == true }) { NSApp.hide(nil) }
        }
    }
}

/// Alle geöffneten Apps; die mit sichtbarem Fenster zuerst, vorderste ganz oben.
/// Fensterbesitzer lassen sich ohne Bildschirmaufnahme-Berechtigung auslesen.
func runningApps() -> [AppRef] {
    let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
    var rank: [pid_t: Int] = [:]
    for (i, w) in windows.enumerated() where w[kCGWindowLayer as String] as? Int == 0 {
        if let pid = w[kCGWindowOwnerPID as String] as? pid_t, rank[pid] == nil { rank[pid] = i }
    }
    return NSWorkspace.shared.runningApplications
        .filter { $0.activationPolicy == .regular && $0.bundleIdentifier != Bundle.main.bundleIdentifier }
        .sorted {
            let a = rank[$0.processIdentifier] ?? .max, b = rank[$1.processIdentifier] ?? .max
            if a != b { return a < b }
            return ($0.localizedName ?? "").localizedCaseInsensitiveCompare($1.localizedName ?? "") == .orderedAscending
        }
        .compactMap { a in a.bundleIdentifier.map { AppRef(id: $0, name: a.localizedName ?? $0) } }
}

func chooseApp() -> AppRef? {
    let panel = NSOpenPanel()
    panel.directoryURL = URL(fileURLWithPath: "/Applications")
    panel.allowedContentTypes = [.application]
    panel.prompt = loc("Allow", "Freigeben", "İzin Ver")
    NSApp.activate(ignoringOtherApps: true)
    guard panel.runModal() == .OK, let url = panel.url, let id = Bundle(url: url)?.bundleIdentifier else { return nil }
    return AppRef(id: id, name: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""))
}
