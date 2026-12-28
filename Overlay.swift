// Vollbild-Hinweis auf allen Bildschirmen. Der Hintergrund lässt Klicks durch,
// damit man kurz etwas nachsehen kann; nur die Karte in der Mitte ist klickbar.
import AppKit
import SwiftUI

private final class FirstClickHostingView<V: View>: NSHostingView<V> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class Overlay {
    private var windows: [NSWindow] = []
    var isVisible: Bool { !windows.isEmpty }

    func showWarning(task: String, onBack: @escaping () -> Void) {
        show(Card(headline: loc("Go back!", "Geh zurück!", "Geri dön!"), task: task,
                  note: loc("This app isn’t part of this task.", "Diese App gehört nicht zu diesem Task.", "Bu uygulama bu göreve ait değil."), tint: .red,
                  primary: loc("Back to my task", "Zurück zur Aufgabe", "Göreve dön"), action: onBack, secondary: nil, secondaryAction: {}))
    }

    func showDone(task: String, summary: String, onNew: @escaping () -> Void) {
        show(Card(headline: loc("Time’s up!", "Zeit um!", "Süre doldu!"), task: task, note: summary, tint: .green,
                  primary: loc("Done", "Fertig", "Tamam"), action: { [weak self] in self?.hide() },
                  secondary: loc("New task", "Neuer Task", "Yeni görev"), secondaryAction: onNew))
    }

    func hide() {
        windows.forEach { $0.orderOut(nil) }
        windows = []
    }

    private func show(_ card: Card) {
        hide()
        for screen in NSScreen.screens {
            let back = panel(screen.frame)
            back.ignoresMouseEvents = true
            back.contentView = NSHostingView(rootView: Backdrop(tint: card.tint, task: card.task))
            back.orderFrontRegardless()

            let host = FirstClickHostingView(rootView: card)
            let size = host.fittingSize
            let front = panel(NSRect(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2,
                                     width: size.width, height: size.height))
            front.contentView = host
            front.orderFrontRegardless()
            windows += [back, front]
        }
    }

    private func panel(_ frame: NSRect) -> NSPanel {
        let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar   // über Vollbild-Apps, aber unter geöffneten Menüs
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false
        return p
    }
}

private struct Backdrop: View {
    let tint: Color
    let task: String
    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
            Rectangle().strokeBorder(tint, lineWidth: 14)
            VStack {
                banner
                Spacer()
                banner
            }
            .padding(.vertical, 60)
        }
        .ignoresSafeArea()
    }
    private var banner: some View {
        Text(task.uppercased(with: language.locale))
            .font(.system(size: 40, weight: .heavy))
            .lineLimit(1)
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 40)
    }
}

// Eigener Stil: System-Buttons wirken im nicht aktiven Panel ausgegraut
private struct PillStyle: ButtonStyle {
    let fill: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold)).foregroundStyle(.white)
            .padding(.horizontal, 26).padding(.vertical, 11)
            .background(fill.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .contentShape(Capsule())
    }
}

private struct Card: View {
    let headline: String, task: String, note: String
    let tint: Color
    let primary: String
    let action: () -> Void
    let secondary: String?
    let secondaryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(headline).font(.system(size: 64, weight: .black)).foregroundStyle(tint)
            Text(loc("Focus on: ", "Kümmere dich um: ", "Odaklan: ") + task)
                .font(.system(size: 28, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(note).font(.title3).foregroundStyle(.primary.opacity(0.7))
            HStack(spacing: 12) {
                if let secondary { Button(secondary, action: secondaryAction).buttonStyle(PillStyle(fill: .gray.opacity(0.35))) }
                Button(primary, action: action).buttonStyle(PillStyle(fill: tint))
            }
            .padding(.top, 8)
        }
        .padding(40)
        .frame(width: 620)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 32))
    }
}
