// Fenster für Historie und Einstellungen
import AppKit
import ServiceManagement
import SwiftUI

extension Controller {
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
