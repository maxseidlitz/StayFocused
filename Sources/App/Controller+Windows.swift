// Fenster für Historie und Einstellungen
import AppKit
import ServiceManagement
import SwiftUI

extension Controller {
    func showHistory() {
        sfdbg("showHistory old=\(historyWindow != nil) hidden=\(NSApp.isHidden)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let w = self.historyWindow
            sfdbg("later visible=\(w?.isVisible == true) hidden=\(NSApp.isHidden) active=\(NSApp.isActive) \(w?.frame ?? .zero)")
        }
        popover.performClose(nil)
        accrue()
        if let session { history.save(session) }
        historyWindow?.close()
        historyWindow = openWindow(loc("History", "Historie", "Geçmiş"), HistoryView(controller: self))
    }

    func showSettings() {
        popover.performClose(nil)
        settingsWindow?.close()
        autostart = SMAppService.mainApp.status == .enabled   // evtl. in den Systemeinstellungen geändert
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
}

func sfdbg(_ line: String) {
    let url = URL(fileURLWithPath: "/tmp/sfdbg.log")
    let old = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    try? (old + "\(Int(ProcessInfo.processInfo.systemUptime) % 10000) \(line)\n").write(to: url, atomically: true, encoding: .utf8)
}
