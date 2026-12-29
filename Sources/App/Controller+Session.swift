// Ablauf einer Sitzung: Start, Takt, App-Wechsel, Warnung, Ende
import AppKit

extension Controller {
    func start(task: String, minutes: Int, apps: [AppRef]) {
        stop()
        overlay.hide()
        popover.performClose(nil)
        closeNudge()
        session = Session(task: task, planned: Double(minutes * 60), allowed: apps)
        engine.begin(allowed: apps, now: now)
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep,
                                                         reason: "Task running")
        startTimer()
        hotKey = HotKey { [weak self] in self?.toggleCapture() }
        goBack()
        switched(to: NSWorkspace.shared.frontmostApplication)
    }

    func stop() {
        accrue()
        guard let s = session else { return }
        history.save(s)
        session = nil
        timer?.invalidate()
        timer = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
        hotKey = nil
        closeCapture()
        hops.reset()
        overlay.hide()
        updateTitle()
    }

    func accrue() {
        guard let seconds = engine.takeElapsed(now: now) else { return }
        session?.add(seconds, app: engine.current)
    }

    func away(_ reason: AwayReason, _ isAway: Bool) {
        accrue()
        engine.setAway(reason, isAway)
        hops.reset()
        if isAway { closeNudge() }
        // Die "Zeit um"-Karte (session == nil) bleibt stehen
        if isAway, session != nil { overlay.hide() }
    }

    func switched(to app: NSRunningApplication?) {
        accrue()
        engine.activate(trackedApp(id: app?.bundleIdentifier, name: app?.localizedName,
                                   ownID: Bundle.main.bundleIdentifier),
                        frontmostID: app?.bundleIdentifier)
        watchHopping(engine.current)
        evaluate()
        updateTitle()
    }

    /// Warnung ein- oder ausblenden
    func evaluate() {
        switch engine.evaluate(session, now: now, warningVisible: overlay.isVisible) {
        case .keep: break
        case .hide: overlay.hide()
        case .warn: warn()
        }
    }

    private func startTimer() {
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        // Falls eine Aktivierungs-Meldung ausbleibt
        let front = NSWorkspace.shared.frontmostApplication
        if engine.missedSwitch(frontmostID: front?.bundleIdentifier) { switched(to: front) }
        accrue()
        guard let s = session else { return }
        if s.isFinished { return finish(s) }
        if engine.takeSaveDue(now: now) { history.save(s) }
        evaluate()
        updateTitle()
    }

    private func finish(_ s: Session) {
        let task = s.task, summary = doneSummary(s)
        stop()
        NSSound(named: "Glass")?.play()
        overlay.showDone(task: task, summary: summary, onNew: { [weak self] in
            self?.overlay.hide()
            self?.showPanel()
        })
    }

    private func warn() {
        guard let task = session?.task else { return }
        if engine.takeNewDetour() { session?.distractions += 1 }
        NSSound(named: "Funk")?.play()
        overlay.showWarning(task: task, nextStep: session?.nextStep,
                            onBack: { [weak self] in self?.goBack() },
                            onPeek: { [weak self] step in self?.peek(nextStep: step) })
    }

    /// "Kurz raus": Warnung für zwei Minuten aussetzen
    func peek(nextStep: String) {
        accrue()
        guard var s = session else { return }
        s.recordPeek(nextStep: nextStep)
        session = s
        history.save(s)
        engine.startPeek(now: now)
        overlay.hide()
        updateTitle()
    }
}
