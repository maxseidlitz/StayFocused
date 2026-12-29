// Spring-Radar: sanfter Hinweis statt Vollbild, wenn ohne Task viel gesprungen wird
import AppKit
import SwiftUI

extension Controller {
    static let radarKey = "radar"
    static let nudgeSeconds: TimeInterval = 20

    var radarEnabled: Bool { UserDefaults.standard.object(forKey: Self.radarKey) as? Bool ?? true }

    func setRadar(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: Self.radarKey)
        objectWillChange.send()
        hops.reset()
        if !on { closeNudge() }
    }

    func watchHopping(_ app: AppRef?) {
        // Bei offenem Panel nicht zählen, sonst verfiele der Hinweis samt Ruhezeit
        guard session == nil, radarEnabled, !engine.isAway, !popover.isShown, let app else { return }
        if hops.record(app.id, now: now) { showNudge() }
    }

    func showNudge() {
        guard !popover.isShown, let screen = NSScreen.main else { return }
        closeNudge()
        let view = NudgeView(onStart: { [weak self] in
            self?.closeNudge()
            self?.showPanel()
        }, onDismiss: { [weak self] in self?.closeNudge() })
        let host = FirstClickHostingView(rootView: view)
        let size = host.fittingSize
        let area = screen.visibleFrame
        let origin = NSPoint(x: area.maxX - size.width - 16, y: area.maxY - size.height - 12)
        let panel = KeyPanel.floating(NSRect(origin: origin, size: size))
        panel.contentView = host
        panel.orderFrontRegardless()
        nudgePanel = panel
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.nudgeSeconds) { [weak self, weak panel] in
            if let panel, self?.nudgePanel === panel { self?.closeNudge() }
        }
    }

    func closeNudge() {
        nudgePanel?.orderOut(nil)
        nudgePanel = nil
    }
}
