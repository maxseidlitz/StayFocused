// Einrichtung beim Start: Menüleiste, Beobachter, Autostart, Begrüßung
import AppKit

extension Controller {
    func installStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        item.button?.imagePosition = .imageLeading
        statusItem = item
        popover.behavior = .transient
        popover.delegate = self
    }

    func observeAppSwitches() {
        let center = NSWorkspace.shared.notificationCenter
        let name = NSWorkspace.didActivateApplicationNotification
        center.addObserver(forName: name, object: nil, queue: .main) { [weak self] n in
            self?.switched(to: n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
        }
    }

    // Schlaf, gesperrter Bildschirm, Benutzerwechsel: Timer pausiert
    func observeAwayEvents() {
        let workspace = NSWorkspace.shared.notificationCenter
        observeAway(.sleep, in: workspace,
                    begin: NSWorkspace.willSleepNotification, end: NSWorkspace.didWakeNotification)
        observeAway(.screen, in: workspace,
                    begin: NSWorkspace.screensDidSleepNotification, end: NSWorkspace.screensDidWakeNotification)
        observeAway(.user, in: workspace,
                    begin: NSWorkspace.sessionDidResignActiveNotification,
                    end: NSWorkspace.sessionDidBecomeActiveNotification)
        observeAway(.lock, in: DistributedNotificationCenter.default(),
                    begin: Notification.Name("com.apple.screenIsLocked"),
                    end: Notification.Name("com.apple.screenIsUnlocked"))
    }

    private func observeAway(_ reason: AwayReason,
                             in center: NotificationCenter,
                             begin: Notification.Name,
                             end: Notification.Name) {
        center.addObserver(forName: begin, object: nil, queue: .main) { [weak self] _ in self?.away(reason, true) }
        center.addObserver(forName: end, object: nil, queue: .main) { [weak self] _ in self?.away(reason, false) }
    }

    // Autostart einmalig einschalten; danach gilt der Schalter im Panel.
    // Nur aus "Programme": von der DMG aus gestartet zeigte das Anmeldeobjekt ins Leere.
    func enableAutostartOnce() {
        let alreadySet = UserDefaults.standard.bool(forKey: "autostartSet")
        guard shouldEnableAutostart(bundlePath: Bundle.main.bundlePath, alreadySet: alreadySet) else { return }
        setAutostart(true)
        // Schlägt die Anmeldung fehl, beim nächsten Start erneut versuchen
        if autostart { UserDefaults.standard.set(true, forKey: "autostartSet") }
    }

    func welcomeOnce() {
        guard !UserDefaults.standard.bool(forKey: "welcomed") else { return }
        UserDefaults.standard.set(true, forKey: "welcomed")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.showPanel() }
    }
}
