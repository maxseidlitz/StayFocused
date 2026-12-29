// Autostart und Sprache
import AppKit
import ServiceManagement

extension Controller {
    func setAutostart(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSLog("Autostart: \(error)")
        }
        autostart = SMAppService.mainApp.status == .enabled
    }

    func setLanguage(_ choice: Language?) {
        UserDefaults.standard.set(choice?.rawValue, forKey: "language")   // nil löscht die Wahl
        language = choice ?? systemLanguage()
        appLanguage = language
        installEditMenu()
        historyWindow?.close()
        settingsWindow?.title = loc("Settings", "Einstellungen", "Ayarlar")
        if session != nil { overlay.hide() }   // erscheint beim nächsten Tick in der neuen Sprache
        updateTitle()
    }
}
