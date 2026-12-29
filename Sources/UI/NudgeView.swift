// Kleine Karte oben rechts: "Du springst gerade."
import SwiftUI

struct NudgeView: View {
    let onStart: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(loc("You’re hopping around.", "Du springst gerade.", "Oradan oraya atlıyorsun."),
                  systemImage: "hare")
                .font(.title3.weight(.semibold))
            Text(loc("Pick one thing for the next while?", "Magst du dir eine Sache aussuchen?",
                     "Bir süreliğine tek bir iş seçmek ister misin?"))
                .foregroundStyle(.secondary)
            HStack {
                Button(loc("Pick a task", "Task wählen", "Görev seç"), action: onStart)
                    .buttonStyle(PillStyle(fill: .accentColor))
                Button(loc("Not now", "Jetzt nicht", "Şimdi değil"), action: onDismiss)
                    .buttonStyle(PillStyle(fill: .gray.opacity(0.35)))
            }
        }
        .padding(18)
        .frame(width: 340, alignment: .leading)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
    }
}
