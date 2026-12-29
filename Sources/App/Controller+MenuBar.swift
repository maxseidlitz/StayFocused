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
        sfdbg("install monitor, previous=\(clickMonitor != nil)")
        _ = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp]) { event in
            sfdbg("local \(event.type.rawValue) \(event.window.map { "\(type(of: $0)) \($0.frame)" } ?? "nil")")
            return event
        }
        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            sfdbg("GLOBAL click at \(NSEvent.mouseLocation) win=\(event.windowNumber) active=\(NSApp.isActive)")
            self?.popover.performClose(nil)
        }
    }

    func removeClickMonitor() {
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
    }
}
