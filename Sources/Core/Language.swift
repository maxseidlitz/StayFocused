// Sprache: wie das System (sonst Englisch), in den Einstellungen änderbar
import Foundation

enum Language: String, CaseIterable {
    case en, de, tr

    var name: String {
        switch self {
        case .en: return "English"
        case .de: return "Deutsch"
        case .tr: return "Türkçe"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }
}

/// Erste unterstützte Sprache aus den Systemeinstellungen, z. B. "de-DE" → .de
func systemLanguage(_ preferred: [String] = Locale.preferredLanguages) -> Language {
    preferred.lazy.compactMap { Language(rawValue: String($0.prefix(2))) }.first ?? .en
}

/// nil = wie das System
var chosenLanguage: Language? { Language(rawValue: UserDefaults.standard.string(forKey: "language") ?? "") }
var language = chosenLanguage ?? systemLanguage()

func loc(_ en: String, _ de: String, _ tr: String) -> String {
    switch language {
    case .en: return en
    case .de: return de
    case .tr: return tr
    }
}
