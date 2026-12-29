// Inhalt des Menüleisten-Popovers
import SwiftUI

struct PanelView: View {
    @ObservedObject var controller: Controller

    var body: some View {
        VStack(spacing: 14) {
            if let s = controller.session {
                RunningView(controller: controller, session: s)
            } else {
                SetupView(controller: controller)
            }
            Divider()
            footer
        }
        .padding(16)
        .frame(width: 320)
        .id(controller.appLanguage)   // alle Texte neu aufbauen
    }

    private var footer: some View {
        HStack {
            Button { controller.showSettings() } label: {
                Label(loc("Settings", "Einstellungen", "Ayarlar"), systemImage: "gearshape")
            }
            Spacer()
            Button { controller.showHistory() } label: { Image(systemName: "chart.bar.fill") }
                .help(loc("History", "Historie", "Geçmiş"))
            Button { NSApp.terminate(nil) } label: { Image(systemName: "power") }
                .help(loc("Quit", "Beenden", "Çıkış"))
        }
        .buttonStyle(.glass)
    }
}
