// "Gedanken parken": kleines Feld über allem, ohne die aktuelle App zu verlassen
import AppKit
import SwiftUI

extension Controller {
    func toggleCapture() {
        if capturePanel != nil { closeCapture() } else { showCapture() }
    }

    func showCapture() {
        guard session != nil, let screen = NSScreen.main else { return }
        popover.performClose(nil)
        if let capturePanel { return capturePanel.makeKeyAndOrderFront(nil) }   // nie zwei Felder
        let view = CaptureView(onChange: { [weak self] text in self?.captureDraft = text },
                               onSubmit: { [weak self] text in self?.park(text) },
                               onCancel: { [weak self] in self?.closeCapture() })
        let host = NSHostingView(rootView: view)
        let size = host.fittingSize
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.midY + screen.frame.height / 6)
        let panel = KeyPanel.floating(NSRect(origin: origin, size: size))
        panel.level = .popUpMenu   // auch über dem Warnbild
        panel.contentView = host
        panel.makeKeyAndOrderFront(nil)
        capturePanel = panel
    }

    func park(_ text: String) {
        closeCapture()   // leert auch den Entwurf
        guard var s = session else { return }
        s.park(text)
        session = s
        history.save(s)
    }

    func closeCapture() {
        capturePanel?.orderOut(nil)
        capturePanel = nil
        captureDraft = ""
        yieldFocus()
    }
}
