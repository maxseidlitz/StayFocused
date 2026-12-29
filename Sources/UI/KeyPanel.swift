// Schwebendes, randloses Panel, das Tastatur annimmt, ohne die App zu aktivieren
import AppKit

final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }

    static func floating(_ frame: NSRect) -> KeyPanel {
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

    // Die App ist nicht aktiv, das Bearbeiten-Menü greift nicht: ⌘X/C/V/A selbst weiterreichen
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let actions: [String: Selector] = ["x": #selector(NSText.cut(_:)), "c": #selector(NSText.copy(_:)),
                                           "v": #selector(NSText.paste(_:)), "a": #selector(NSText.selectAll(_:))]
        if event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
           let action = actions[event.charactersIgnoringModifiers ?? ""] {
            return NSApp.sendAction(action, to: nil, from: self)
        }
        return super.performKeyEquivalent(with: event)
    }
}
