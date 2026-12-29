// Regeln rund um Apps
import Foundation

// Systemprozesse, die weder warnen noch als App-Zeit zählen
let neutralApps: Set<String> = [
    "com.apple.loginwindow", "com.apple.SecurityAgent", "com.apple.coreservices.uiagent",
    "com.apple.UserNotificationCenter", "com.apple.accessibility.universalAccessAuthAgent",
    "com.apple.Spotlight",
]

/// Die App, deren Zeit zählt; nil für neutrale Prozesse und dieses Tool selbst
func trackedApp(id: String?, name: String?, ownID: String?) -> AppRef? {
    guard let id, id != ownID, !neutralApps.contains(id) else { return nil }
    return AppRef(id: id, name: name ?? id)
}

/// Soll eine App beim Start bzw. bei "Zurück" ausgeblendet werden?
func shouldHide(_ id: String?, session: Session?, ownID: String?) -> Bool {
    guard let id, id != ownID else { return false }
    return session?.isAllowed(id) == false
}

/// Kandidat für die Liste geöffneter Apps
struct OpenApp {
    let ref: AppRef
    let windowRank: Int   // Position des vordersten Fensters, Int.max ohne Fenster
}

/// Apps mit sichtbarem Fenster zuerst (vorderste oben), dann nach Name
func orderedByWindow(_ apps: [OpenApp]) -> [AppRef] {
    apps.sorted {
        if $0.windowRank != $1.windowRank { return $0.windowRank < $1.windowRank }
        return $0.ref.name.localizedCaseInsensitiveCompare($1.ref.name) == .orderedAscending
    }
    .map(\.ref)
}

/// Anzeigename ohne Dateiendung
func appDisplayName(_ fileName: String) -> String {
    fileName.replacingOccurrences(of: ".app", with: "")
}

/// Autostart nur einmalig und nur aus "Programme" einschalten
func shouldEnableAutostart(bundlePath: String, alreadySet: Bool) -> Bool {
    bundlePath.hasPrefix("/Applications/") && !alreadySet
}
