// Vollbild-Hinweis auf allen Bildschirmen. Der Hintergrund lässt Klicks durch,
// damit man kurz etwas nachsehen kann; nur die Karte in der Mitte ist klickbar.
import AppKit
import SwiftUI

final class FirstClickHostingView<V: View>: NSHostingView<V> {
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

    func showWarning(task: String,
                     nextStep: String?,
                     onBack: @escaping () -> Void,
                     onStay: @escaping (String) -> Void,
                     onPeek: @escaping (String) -> Void) {
        let card = WarningCard(task: task, nextStep: nextStep, onBack: onBack, onStay: onStay, onPeek: onPeek)
        show(card, tint: .red, task: task)
    }

    func showDone(_ text: DoneText, onExtend: (() -> Void)?, onNew: @escaping () -> Void) {
        let card = OverlayCard(text: text, onExtend: onExtend, onNew: onNew,
                               onDone: { [weak self] in self?.hide() })
        show(card, tint: .green, task: text.task)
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
        let back = KeyPanel.floating(screen.frame)
        back.ignoresMouseEvents = true
        back.contentView = NSHostingView(rootView: OverlayBackdrop(tint: tint, task: task))
        back.orderFrontRegardless()
        return back
    }

    private func cardPanel(_ card: some View, on screen: NSScreen) -> NSPanel {
        let host = FirstClickHostingView(rootView: card)
        let size = host.fittingSize
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2)
        let front = KeyPanel.floating(NSRect(origin: origin, size: size))
        front.contentView = host
        front.orderFrontRegardless()
        return front
    }
}
