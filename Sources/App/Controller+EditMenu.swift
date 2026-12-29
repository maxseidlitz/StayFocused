// Ohne Hauptmenü funktionieren ⌘C/⌘V/⌘A im Textfeld nicht
import AppKit

extension Controller {
    func installEditMenu() {
        let main = NSMenu(), item = NSMenuItem()
        item.submenu = makeEditMenu()
        main.addItem(item)
        NSApp.mainMenu = main
    }

    private func makeEditMenu() -> NSMenu {
        let edit = NSMenu(title: loc("Edit", "Bearbeiten", "Düzen"))
        edit.addItem(withTitle: loc("Cut", "Ausschneiden", "Kes"),
                     action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: loc("Copy", "Kopieren", "Kopyala"),
                     action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: loc("Paste", "Einsetzen", "Yapıştır"),
                     action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: loc("Select All", "Alles auswählen", "Tümünü Seç"),
                     action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        edit.addItem(withTitle: loc("Close", "Schließen", "Kapat"),
                     action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        return edit
    }
}
