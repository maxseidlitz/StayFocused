// Apps ausblenden, zurückholen und freigeben
import AppKit

extension Controller {
    func goBack() {
        guard let s = session else { return }
        hideOthers()
        let target = engine.returnTarget(allowed: s.allowed) {
            !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty
        }
        guard let id = target, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
    }

    // Beim Start und bei "Zurück zur Aufgabe" alles ausblenden, was nicht zum Task gehört
    // (wie ⌘H, braucht keine Berechtigung)
    private func hideOthers() {
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            guard shouldHide(app.bundleIdentifier, session: session, ownID: Bundle.main.bundleIdentifier)
            else { continue }
            app.hide()
        }
    }

    func toggle(_ app: AppRef) {
        accrue()
        guard var s = session else { return }
        s.toggleAllowed(app)
        // Beim Dateidialog ("Andere App…") ist diese App vorne: dann zählt die zuletzt vordere
        if s.isAllowed(app.id), app.id == engine.current?.id ?? previousApp?.bundleIdentifier {
            engine.cancelDetour()
        }
        session = s
        history.save(s)
        engine.restartGrace()
        overlay.hide()
        evaluate()
        updateTitle()
    }

    func pickOther() {
        popover.performClose(nil)
        guard let app = chooseApp(), session?.isAllowed(app.id) == false else { return }
        toggle(app)
    }
}
