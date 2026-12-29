// Eingabefeld zum Parken eines Gedankens
import SwiftUI

struct CaptureView: View {
    var onChange: (String) -> Void = { _ in }
    let onSubmit: (String) -> Void
    let onCancel: () -> Void
    @State private var text = ""
    @FocusState private var focus: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionCaption(loc("Park a thought. ⏎ saves, Esc closes", "Gedanken parken. ⏎ speichert, Esc schließt",
                               "Düşünceyi park et. ⏎ kaydeder, Esc kapatır"))
            TextField(loc("What popped into your head?", "Was ist dir gerade eingefallen?", "Aklına ne geldi?"),
                      text: $text)
                .textFieldStyle(.plain).font(.title2).focused($focus)
                .onSubmit { onSubmit(text) }
                .onChange(of: text) { _, new in onChange(new) }
        }
        .padding(18)
        .frame(width: 460)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
        .onExitCommand(perform: onCancel)
        .onAppear { focus = true }
    }
}
