// Kleine Karte oben rechts: ohne Ton, ohne Fokus, verschwindet von selbst
import AppKit
import SwiftUI

extension Controller {
    static let cornerSeconds: TimeInterval = 20

    func showCorner(_ view: some View) {
        guard !popover.isShown, let screen = NSScreen.main else { return }
        closeCorner()
        let host = FirstClickHostingView(rootView: view)
        let size = host.fittingSize
        let area = screen.visibleFrame
        let origin = NSPoint(x: area.maxX - size.width - 16, y: area.maxY - size.height - 12)
        let panel = KeyPanel.floating(NSRect(origin: origin, size: size))
        panel.contentView = host
        panel.orderFrontRegardless()
        cornerPanel = panel
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.cornerSeconds) { [weak self, weak panel] in
            if let panel, self?.cornerPanel === panel { self?.closeCorner() }
        }
    }

    func closeCorner() {
        cornerPanel?.orderOut(nil)
        cornerPanel = nil
    }

    /// "Willkommen zurück": woran du warst. Nicht, wenn gerade eine fremde App vorne ist.
    func showReturnCard() {
        guard let s = session else { return }
        if let app = engine.current, !s.isAllowed(app.id) { return }
        showCorner(ReturnCard(task: s.task, nextStep: s.nextStep, onDismiss: { [weak self] in self?.closeCorner() }))
    }
}
