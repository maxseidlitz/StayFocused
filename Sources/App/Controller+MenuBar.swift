// Menüleisten-Titel und Panel (Popover)
import AppKit
import SwiftUI

extension Controller {
    func updateTitle() {
        guard let button = statusItem?.button else { return }
        let symbol = session != nil && overlay.isVisible ? "exclamationmark.triangle.fill" : "target"
        button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "StayFocused")
        if let s = session {
            button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
            button.title = menuTitle(task: s.task, remaining: s.remaining,
                                     peek: engine.peekRemaining(now: now))
        } else {
            button.title = ""
        }
    }

    @objc func togglePanel() {
        if popover.isShown { popover.performClose(nil) } else { showPanel() }
    }

    func showPanel() {
        guard let button = statusItem?.button, !popover.isShown else { return }
        accrue()
        closeCorner()
        let host = NSHostingController(rootView: PanelView(controller: self))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        // Nur ohne laufenden Task aktivieren (Tippen); sonst bliebe die Warnung weg
        if session == nil { NSApp.activate(ignoringOtherApps: true) }
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        host.view.window?.level = .popUpMenu   // über dem Warn-Overlay
        host.view.window?.makeKey()
        installClickMonitor()
    }

    private func installClickMonitor() {
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.closePanelAfterOutsideClick()
        }
    }

    // macOS meldet Klicks ins eigene Panel manchmal auch als "außerhalb" (z. B. wenn die App
    // gerade erst aktiv wird). Dann darf es nicht zugehen, sonst geht der Klick verloren.
    private func closePanelAfterOutsideClick() {
        let frame = popover.contentViewController?.view.window?.frame
        if frame?.contains(NSEvent.mouseLocation) != true { popover.performClose(nil) }
    }

    func removeClickMonitor() {
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
    }
}
