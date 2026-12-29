// Spring-Radar: sanfter Hinweis statt Vollbild, wenn ohne Task viel gesprungen wird
import AppKit

extension Controller {
    static let radarKey = "radar"

    var radarEnabled: Bool { UserDefaults.standard.object(forKey: Self.radarKey) as? Bool ?? true }

    func setRadar(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: Self.radarKey)
        objectWillChange.send()
        hops.reset()
        if !on { closeCorner() }
    }

    func watchHopping(_ app: AppRef?) {
        // Bei offenem Panel nicht zählen, sonst verfiele der Hinweis samt Ruhezeit
        guard session == nil, radarEnabled, !engine.isAway, !popover.isShown, let app else { return }
        if hops.record(app.id, now: now) { showNudge() }
    }

    func showNudge() {
        showCorner(NudgeView(onStart: { [weak self] in
            self?.closeCorner()
            self?.showPanel()
        }, onDismiss: { [weak self] in self?.closeCorner() }))
    }
}
