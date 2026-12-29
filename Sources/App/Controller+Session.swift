// Ablauf einer Sitzung: Start, Takt, App-Wechsel, Warnung, Ende
import AppKit

extension Controller {
    static let extensionSeconds: TimeInterval = 600

    func start(task: String, minutes: Int, apps: [AppRef]) {
        stop()
        engine.begin(allowed: apps, now: now)
        run(Session(task: task, planned: Double(minutes * 60), allowed: apps))
    }

    /// "+10 min" auf der "Zeit um"-Karte
    func extend(_ finished: Session) {
        guard session == nil else { return }
        var longer = finished
        longer.extend(by: Self.extensionSeconds)
        engine.resume(allowed: longer.allowed, now: now)
        run(longer)
        history.save(longer)
    }

    private func run(_ next: Session) {
        overlay.hide()
        popover.performClose(nil)
        closeCorner()
        session = next
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep,
                                                         reason: "Task running")
        startTimer()
        hotKey = HotKey { [weak self] in self?.toggleCapture() }
        goBack()
        switched(to: NSWorkspace.shared.frontmostApplication)
    }

    @discardableResult
    func stop() -> Session? {
        accrue()
        guard var s = session else { return nil }
        s.park(captureDraft)   // halb getippt ist auch geparkt
        history.save(s)
        session = nil
        timer?.invalidate()
        timer = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
        hotKey = nil
        closeCapture()
        closeCorner()
        hops.reset()
        overlay.hide()
        updateTitle()
        return s
    }

    /// "Task beenden": mit geparkten Gedanken erscheint die Liste
    func endTask() {
        popover.performClose(nil)
        guard let s = stop(), s.parked?.isEmpty == false else { return }
        showSummary(s, headline: loc("Task ended", "Task beendet", "Görev bitti"))
    }

    func accrue() {
        guard let seconds = engine.takeElapsed(now: now) else { return }
        session?.add(seconds, app: engine.current)
    }

    func away(_ reason: AwayReason, _ isAway: Bool) {
        accrue()
        let gone = engine.setAway(reason, isAway)
        hops.reset()
        if isAway { closeCorner() }
        // Die "Zeit um"-Karte (session == nil) bleibt stehen
        if isAway, session != nil { overlay.hide() }
        if let gone, gone >= FocusEngine.longAway { showReturnCard() }
    }

    func switched(to app: NSRunningApplication?) {
        accrue()
        if let app, app.bundleIdentifier != Bundle.main.bundleIdentifier { previousApp = app }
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
        if let back = engine.takeHomecoming() { welcome(back) }
    }

    private func welcome(_ back: Homecoming) {
        session?.recordReturn()
        // Zurück während "Kurz raus": der gemerkte Schritt wartet
        if back.duringPeek, session?.nextStep != nil { showReturnCard() }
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
        if s.isFinished { return finish() }
        if engine.takeSaveDue(now: now) { history.save(s) }
        evaluate()
        updateTitle()
    }

    private func finish() {
        guard let s = stop() else { return }
        NSSound(named: "Glass")?.play()
        showSummary(s, headline: loc("Time’s up!", "Zeit um!", "Süre doldu!"),
                    onExtend: { [weak self] in self?.extend(s) })
    }

    private func showSummary(_ s: Session, headline: String, onExtend: (() -> Void)? = nil) {
        let text = DoneText(headline: headline, task: s.task, summary: doneSummary(s))
        overlay.showDone(text, onExtend: onExtend, onNew: { [weak self] in
            self?.overlay.hide()
            self?.showPanel()
        })
    }

    private func warn() {
        guard let task = session?.task else { return }
        if engine.takeNewDetour() { session?.distractions += 1 }
        NSSound(named: "Funk")?.play()
        closeCorner()
        overlay.showWarning(task: task, nextStep: session?.nextStep,
                            onBack: { [weak self] in self?.goBack() },
                            onStay: { [weak self] step in self?.stay(nextStep: step) },
                            onPeek: { [weak self] step in self?.peek(nextStep: step) })
    }

    /// "Doch dranbleiben": der eingetippte Schritt geht nicht verloren
    func stay(nextStep: String) {
        session?.noteStep(nextStep)
        if let session { history.save(session) }
        goBack()
    }

    func clearNextStep() {
        session?.nextStep = nil
        if let session { history.save(session) }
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
