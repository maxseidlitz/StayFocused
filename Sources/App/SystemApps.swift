// Laufende Apps auslesen und eine App von Hand wählen
import AppKit
import UniformTypeIdentifiers

/// Alle geöffneten Apps; die mit sichtbarem Fenster zuerst, vorderste ganz oben.
func runningApps() -> [AppRef] {
    let rank = windowRanks()
    let apps = NSWorkspace.shared.runningApplications
        .filter { $0.activationPolicy == .regular && $0.bundleIdentifier != Bundle.main.bundleIdentifier }
        .compactMap { a in
            a.bundleIdentifier.map {
                OpenApp(ref: AppRef(id: $0, name: a.localizedName ?? $0),
                        windowRank: rank[a.processIdentifier] ?? .max)
            }
        }
    return orderedByWindow(apps)
}

// Fensterbesitzer lassen sich ohne Bildschirmaufnahme-Berechtigung auslesen
private func windowRanks() -> [pid_t: Int] {
    let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
    let windows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
    var rank: [pid_t: Int] = [:]
    for (i, w) in windows.enumerated() where w[kCGWindowLayer as String] as? Int == 0 {
        if let pid = w[kCGWindowOwnerPID as String] as? pid_t, rank[pid] == nil { rank[pid] = i }
    }
    return rank
}

func chooseApp() -> AppRef? {
    let panel = NSOpenPanel()
    panel.directoryURL = URL(fileURLWithPath: "/Applications")
    panel.allowedContentTypes = [.application]
    panel.prompt = loc("Allow", "Freigeben", "İzin Ver")
    NSApp.activate(ignoringOtherApps: true)
    guard panel.runModal() == .OK, let url = panel.url, let id = Bundle(url: url)?.bundleIdentifier else { return nil }
    return AppRef(id: id, name: appDisplayName(FileManager.default.displayName(atPath: url.path)))
}
