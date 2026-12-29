// Erzeugt die README-Screenshots aus den echten Views mit Beispieldaten.
// Aufruf: screenshots <Zielordner> <en|de|tr>
import AppKit
import SwiftUI

@main
enum Screenshots {
    static let out = URL(fileURLWithPath: CommandLine.arguments[1])
    static var controller: Controller!
    static let popover = NSPopover()
    static let overlay = Overlay()
    static var anchor: NSWindow!
    static var backdrop: NSWindow!

    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)   // taucht so nicht in der App-Liste auf
        app.appearance = NSAppearance(named: .darkAqua)
        useRetina()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { run() }
        app.run()
    }

    static var display: CGVirtualDisplay?

    // Scharfe Bilder: virtuellen 2x-Bildschirm anlegen und zum Hauptbildschirm machen
    static func useRetina() {
        let d = CGVirtualDisplayDescriptor()
        d.queue = .main
        d.name = "Screenshots"
        d.maxPixelsWide = 2880
        d.maxPixelsHigh = 1800
        d.sizeInMillimeters = CGSize(width: 330, height: 206)
        d.vendorID = 0x1234
        d.productID = 0x5678
        d.serialNum = 1
        let settings = CGVirtualDisplaySettings()
        settings.hiDPI = 1
        settings.modes = [CGVirtualDisplayMode(width: 1440, height: 900, refreshRate: 60)]
        let optional: CGVirtualDisplay? = CGVirtualDisplay(descriptor: d)
        guard let virtual = optional, virtual.apply(settings) else { return print("virtual display failed") }
        display = virtual

        var config: CGDisplayConfigRef?
        let old = CGMainDisplayID()
        CGBeginDisplayConfiguration(&config)
        CGConfigureDisplayOrigin(config, virtual.displayID, 0, 0)
        CGConfigureDisplayOrigin(config, old, 1440, 0)
        print("configure:", CGCompleteDisplayConfiguration(config, .forAppOnly).rawValue)
    }

    static func run() {
        let lang = Language(rawValue: CommandLine.arguments[2])!
        try! FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        controller = Controller()
        controller.setLanguage(lang)
        controller.autostart = true

        let preview = AppRef(id: "com.apple.Preview", name: appName("Preview"))
        let editor = AppRef(id: "com.apple.TextEdit", name: appName("TextEdit"))
        let task = loc("Study chapter 3", "Kapitel 3 lernen", "3. bölümü çalış")
        UserDefaults.standard.set(task, forKey: "task")
        UserDefaults.standard.set(45, forKey: "minutes")
        UserDefaults.standard.set(try! JSONEncoder().encode([editor, preview]), forKey: "apps")

        controller.history = History(url: FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).json"))
        for (days, title, minutes, away, count) in [
            (0, task, 45, 210.0, 3),
            (1, loc("Essay introduction", "Hausarbeit Einleitung", "Ödev giriş bölümü"), 60, 240.0, 4),
            (2, loc("Revise for the exam", "Klausur wiederholen", "Sınav tekrarı"), 25, 50.0, 1),
        ] {
            var s = Session(task: title, planned: Double(minutes * 60), allowed: [editor])
            s.start = Date().addingTimeInterval(Double(-days * 86400 - 3600))
            s.add(Double(minutes * 60) - away, app: editor)
            s.add(away, app: AppRef(id: "com.apple.Safari", name: "Safari"))
            s.distractions = count
            s.returns = count
            controller.history.save(s)
        }

        // Unsichtbarer Anker, an dem das Panel wie in der Menüleiste hängt
        let screen = NSScreen.main!.visibleFrame
        anchor = NSWindow(contentRect: NSRect(x: screen.midX, y: screen.maxY - 2, width: 2, height: 2),
                          styleMask: .borderless, backing: .buffered, defer: false)
        anchor.orderFrontRegardless()

        step([
            { showPanel() },
            { capture("auswahl", popover.contentViewController!.view.window!)
              popover.close()
              var s = Session(task: task, planned: 2700, allowed: [editor, preview])
              s.elapsed = 1038; s.distractions = 2; s.returns = 2
              controller.session = s
              showPanel() },
            { capture("laufend", popover.contentViewController!.view.window!)
              popover.close()
              showBackdrop()
              overlay.showWarning(task: task, nextStep: nil, onBack: {}, onStay: { _ in }, onPeek: { _ in }) },
            { capture("warnung", nil)
              print("scale:", NSScreen.main!.backingScaleFactor)
              overlay.hide()
              showExtra(WarningCard(task: task, nextStep: nil, onBack: {}, onStay: { _ in }, onPeek: { _ in }, breathing: true)) },
            { capture("pause", extra)
              showExtra(CaptureView(onSubmit: { _ in }, onCancel: {})) },
            { capture("gedanke", extra)
              showExtra(NudgeView(onStart: {}, onDismiss: {})) },
            { capture("radar", extra)
              extra?.orderOut(nil)
              backdrop.orderOut(nil)
              controller.session = nil
              controller.showHistory() },
            { capture("historie", NSApp.windows.first { $0.title == loc("History", "Historie", "Geçmiş") }!)
              controller.setLanguage(nil)   // wie das System: hier per -AppleLanguages
              controller.showSettings() },
            { capture("einstellungen", NSApp.windows.first { $0.isVisible && $0.title == loc("Settings", "Einstellungen", "Ayarlar") }!)
              exit(0) },
        ])
    }

    static func step(_ steps: [() -> Void]) {
        guard let first = steps.first else { return }
        first()
        Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { _ in step(Array(steps.dropFirst())) }
    }

    static func appName(_ file: String) -> String {
        let url = NSWorkspace.shared.runningApplications.first { $0.bundleIdentifier == "com.apple.\(file)" }
        return url?.localizedName ?? file
    }

    static var extra: NSWindow?

    // Einzelne Karte mittig über dem Hintergrund
    static func showExtra(_ view: some View) {
        extra?.orderOut(nil)
        let host = NSHostingView(rootView: view)
        let size = host.fittingSize
        let screen = NSScreen.main!.frame
        let window = KeyPanel.floating(NSRect(x: screen.midX - size.width / 2, y: screen.midY - size.height / 2,
                                              width: size.width, height: size.height))
        window.contentView = host
        window.orderFrontRegardless()
        extra = window
    }

    static func showPanel() {
        popover.contentViewController = NSHostingController(rootView: PanelView(controller: controller))
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: anchor.contentView!.bounds, of: anchor.contentView!, preferredEdge: .minY)
        popover.contentViewController!.view.window!.makeKey()
    }

    // Neutraler Hintergrund statt des Desktops
    static func showBackdrop() {
        backdrop = NSWindow(contentRect: NSScreen.main!.frame, styleMask: .borderless, backing: .buffered, defer: false)
        backdrop.level = NSWindow.Level(NSWindow.Level.statusBar.rawValue - 1)   // verdeckt das Dock
        backdrop.contentView = NSHostingView(rootView: LinearGradient(
            colors: [Color(red: 0.08, green: 0.06, blue: 0.22), Color(red: 0.14, green: 0.09, blue: 0.36),
                     Color(red: 0.19, green: 0.42, blue: 0.70)],
            startPoint: .bottomLeading, endPoint: .topTrailing).ignoresSafeArea())
        backdrop.orderFrontRegardless()
    }

    static func capture(_ name: String, _ window: NSWindow?) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        p.arguments = ["-x", "-o"] + (window.map { ["-l\($0.windowNumber)"] } ?? [])
            + [out.appendingPathComponent("\(name).png").path]
        try! p.run()
        p.waitUntilExit()
        print("\(name): \(p.terminationStatus)")
    }
}
