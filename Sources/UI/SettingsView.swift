// Einstellungsfenster
import SwiftUI

struct SettingsView: View {
    @ObservedObject var controller: Controller
    @State private var choice = chosenLanguage

    var body: some View {
        Form {
            languagePicker
            Toggle(loc("Launch at login", "Beim Mac-Start öffnen", "Açılışta başlat"), isOn: Binding(
                get: { controller.autostart }, set: { controller.setAutostart($0) }))
            Toggle(isOn: Binding(get: { controller.radarEnabled }, set: { controller.setRadar($0) })) {
                Text(loc("Hop radar", "Spring-Radar", "Zıplama radarı"))
                Text(loc("A gentle hint if you switch apps a lot without a task.",
                         "Sanfter Hinweis, wenn du ohne Task viel zwischen Apps wechselst.",
                         "Görev yokken çok uygulama değiştirirsen nazik bir uyarı."))
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .onChange(of: choice) { _, new in controller.setLanguage(new) }
        .id(controller.appLanguage)
        .frame(width: 420, height: 230)
        .background(.ultraThinMaterial)
    }

    private var languagePicker: some View {
        Picker(loc("Language", "Sprache", "Dil"), selection: $choice) {
            Text(loc("System", "Systemsprache", "Sistem dili") + " (\(systemLanguage().name))").tag(Language?.none)
            Divider()
            ForEach(Language.allCases, id: \.self) { Text($0.name).tag(Language?.some($0)) }
        }
    }
}
