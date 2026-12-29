// Kleine Karte oben rechts: "Willkommen zurück."
import SwiftUI

struct ReturnCard: View {
    let task: String
    let nextStep: String?
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(loc("Welcome back.", "Willkommen zurück.", "Tekrar hoş geldin."), systemImage: "hand.wave")
                .font(.title3.weight(.semibold))
            Text(loc("You were on: ", "Du warst bei: ", "Üzerinde olduğun iş: ") + task)
                .fixedSize(horizontal: false, vertical: true)
            if let nextStep {
                Text(loc("Next step: ", "Nächster Schritt: ", "Sıradaki adım: ") + nextStep)
                    .font(.headline).fixedSize(horizontal: false, vertical: true)
            }
            Button(loc("Got it", "Alles klar", "Tamam"), action: onDismiss)
                .buttonStyle(PillStyle.quiet)
        }
        .padding(18)
        .frame(width: 340, alignment: .leading)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
    }
}
