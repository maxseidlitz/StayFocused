// Vollbild-Hinweis auf allen Bildschirmen. Der Hintergrund lässt Klicks durch,
// damit man kurz etwas nachsehen kann; nur die Karte in der Mitte ist klickbar.
import AppKit
import SwiftUI

private final class FirstClickHostingView<V: View>: NSHostingView<V> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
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

    func showWarning(task: String, onBack: @escaping () -> Void) {
        show(OverlayCard(
            headline: loc("Go back!", "Geh zurück!", "Geri dön!"),
            task: task,
            note: loc("This app isn’t part of this task.", "Diese App gehört nicht zu diesem Task.",
                      "Bu uygulama bu göreve ait değil."),
            tint: .red,
            primary: loc("Back to my task", "Zurück zur Aufgabe", "Göreve dön"),
            action: onBack, secondary: nil, secondaryAction: {}))
    }

    func showDone(task: String, summary: String, onNew: @escaping () -> Void) {
        show(OverlayCard(
            headline: loc("Time’s up!", "Zeit um!", "Süre doldu!"),
            task: task, note: summary, tint: .green,
            primary: loc("Done", "Fertig", "Tamam"), action: { [weak self] in self?.hide() },
            secondary: loc("New task", "Neuer Task", "Yeni görev"), secondaryAction: onNew))
    }

    func hide() {
        windows.forEach { $0.orderOut(nil) }
        windows = []
        rebuild = nil
    }

    private func show(_ card: OverlayCard) {
        hide()
        rebuild = { [weak self] in self?.show(card) }
        for screen in NSScreen.screens {
            windows += [backdropPanel(card, on: screen), cardPanel(card, on: screen)]
        }
    }

    private func backdropPanel(_ card: OverlayCard, on screen: NSScreen) -> NSPanel {
        let back = panel(screen.frame)
        back.ignoresMouseEvents = true
        back.contentView = NSHostingView(rootView: OverlayBackdrop(tint: card.tint, task: card.task))
        back.orderFrontRegardless()
        return back
    }

    private func cardPanel(_ card: OverlayCard, on screen: NSScreen) -> NSPanel {
        let host = FirstClickHostingView(rootView: card)
        let size = host.fittingSize
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2)
        let front = panel(NSRect(origin: origin, size: size))
        front.contentView = host
        front.orderFrontRegardless()
        return front
    }

    private func panel(_ frame: NSRect) -> NSPanel {
        let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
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
