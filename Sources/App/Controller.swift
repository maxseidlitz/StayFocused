// Verbindet Kernlogik mit AppKit. Zustand und Delegate-Einstiege; der Rest liegt in Controller+*.swift
import AppKit
import Combine
import ServiceManagement

final class Controller: NSObject, NSApplicationDelegate, NSPopoverDelegate, NSWindowDelegate, ObservableObject {
    @Published var history = History(url: FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("StayFocused/history.json"))
    @Published var session: Session?
    @Published var autostart = SMAppService.mainApp.status == .enabled
    @Published var appLanguage = language

    let popover = NSPopover()
    var clickMonitor: Any?
    var statusItem: NSStatusItem?
    var timer: Timer?
    var activity: NSObjectProtocol?
    var engine = FocusEngine()
    let overlay = Overlay()
    var historyWindow: NSWindow?
    var settingsWindow: NSWindow?
    var capturePanel: NSPanel?
    var previousApp: NSRunningApplication?   // zuletzt vordere fremde App
    var captureDraft = ""   // noch nicht mit ⏎ bestätigter Gedanke
    var hotKey: HotKey?   // nur während eines Tasks belegt
    var hops = HopDetector()
    var cornerPanel: NSPanel?

    var now: Double { ProcessInfo.processInfo.systemUptime }

    func applicationDidFinishLaunching(_ note: Notification) {
        installStatusItem()
        installEditMenu()
        updateTitle()
        observeAppSwitches()
        observeAwayEvents()
        enableAutostartOnce()
        welcomeOnce()
    }

    // Doppelklick auf die App in "Programme"
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPanel()
        return false
    }

    func applicationWillTerminate(_ note: Notification) { stop() }

    func applicationDidHide(_ note: Notification) {
        sfdbg("didHide " + Thread.callStackSymbols.prefix(14).joined(separator: " / "))
    }

    func popoverWillClose(_ notification: Notification) {
        let names = Thread.callStackSymbols.dropFirst().prefix(14).map { line in
            String(line.split(separator: " ", omittingEmptySubsequences: true).dropFirst(3).first?.prefix(60) ?? "")
        }
        sfdbg("willClose \(names.joined(separator: " < "))")
    }

    func popoverDidClose(_ notification: Notification) {
        sfdbg("popoverDidClose active=\(NSApp.isActive)")
        removeClickMonitor()
        popover.contentViewController = nil
        yieldFocus()
    }

    // Während eines Tasks darf diese App nach Panel oder Parkfeld nicht aktiv bleiben:
    // sonst gilt keine fremde App als vorne und die Warnung bliebe aus
    func yieldFocus() {
        DispatchQueue.main.async {
            guard self.session != nil, self.capturePanel == nil, NSApp.isActive,
                  !NSApp.windows.contains(where: { $0.isVisible && $0.styleMask.contains(.titled) }),
                  let previous = self.previousApp
            else { return }
            // Nicht NSApp.hide: ausgeblendet sähen Bedienungshilfen (VoiceOver) die Warnkarte nicht
            NSApp.yieldActivation(to: previous)
            previous.activate()
        }
    }

    // Fokus an die vorherige App zurückgeben, außer es ist noch ein Fenster offen
    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            let windows = [self.historyWindow, self.settingsWindow]
            if !windows.contains(where: { $0?.isVisible == true }) { NSApp.hide(nil) }
        }
    }
}
