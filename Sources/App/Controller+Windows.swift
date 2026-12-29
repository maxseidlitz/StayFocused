// Fenster für Historie und Einstellungen
import AppKit
import ServiceManagement
import SwiftUI

extension Controller {
    func showHistory() {
        NSLog("SFDBG showHistory old=%d hidden=%d", historyWindow == nil ? 0 : 1, NSApp.isHidden ? 1 : 0)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let w = self.historyWindow
            NSLog("SFDBG later visible=%d hidden=%d active=%d frame=%@", w?.isVisible == true ? 1 : 0,
                  NSApp.isHidden ? 1 : 0, NSApp.isActive ? 1 : 0, NSStringFromRect(w?.frame ?? .zero))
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
