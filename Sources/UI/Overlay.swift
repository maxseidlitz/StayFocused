// Vollbild-Hinweis auf allen Bildschirmen. Der Hintergrund lässt Klicks durch,
// damit man kurz etwas nachsehen kann; nur die Karte in der Mitte ist klickbar.
import AppKit
import SwiftUI

private final class FirstClickHostingView<V: View>: NSHostingView<V> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

// Randlose Panels nehmen sonst keine Tastatur an (Textfeld auf der Warnkarte)
final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

final class Overlay {
    private var windows: [NSWindow] = []
    private var rebuild: (() -> Void)?
    private var screenObserver: NSObjectProtocol?
    var isVisible: Bool { !windows.isEmpty }

    init() {
        // Monitor an- oder abgesteckt: Hinweis auf allen Bildschirmen neu aufbauen
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.rebuild?() }
    }

    func showWarning(task: String,
                     nextStep: String?,
                     onBack: @escaping () -> Void,
                     onPeek: @escaping (String) -> Void) {
        show(WarningCard(task: task, nextStep: nextStep, onBack: onBack, onPeek: onPeek), tint: .red, task: task)
    }

    func showDone(task: String, summary: String, onNew: @escaping () -> Void) {
        let card = OverlayCard(
            headline: loc("Time’s up!", "Zeit um!", "Süre doldu!"),
            task: task, note: summary, tint: .green,
            primary: loc("Done", "Fertig", "Tamam"), action: { [weak self] in self?.hide() },
            secondary: loc("New task", "Neuer Task", "Yeni görev"), secondaryAction: onNew)
        show(card, tint: .green, task: task)
    }

    func hide() {
        windows.forEach { $0.orderOut(nil) }
        windows = []
        rebuild = nil
    }

    private func show(_ card: some View, tint: Color, task: String) {
        hide()
        rebuild = { [weak self] in self?.show(card, tint: tint, task: task) }
        for screen in NSScreen.screens {
            windows += [backdropPanel(tint: tint, task: task, on: screen), cardPanel(card, on: screen)]
        }
    }

    private func backdropPanel(tint: Color, task: String, on screen: NSScreen) -> NSPanel {
        let back = panel(screen.frame)
        back.ignoresMouseEvents = true
        back.contentView = NSHostingView(rootView: OverlayBackdrop(tint: tint, task: task))
        back.orderFrontRegardless()
        return back
    }

    private func cardPanel(_ card: some View, on screen: NSScreen) -> NSPanel {
        let host = FirstClickHostingView(rootView: card)
        let size = host.fittingSize
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2)
        let front = panel(NSRect(origin: origin, size: size))
        front.contentView = host
        front.orderFrontRegardless()
        return front
    }

    private func panel(_ frame: NSRect) -> NSPanel {
        let p = KeyPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        p.level = .statusBar   // über Vollbild-Apps, aber unter geöffneten Menüs
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.hidesOnDeactivate = false
        p.canHide = false   // NSApp.hide nach dem Schließen eines Fensters darf die Warnung nicht schlucken
        p.isReleasedWhenClosed = false
        return p
    }
}
