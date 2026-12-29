// Warnkarte mit zwei Stufen: "Geh zurück!" und "Kurz raus" (Atempause, dann 2 Minuten frei)
import SwiftUI

struct WarningCard: View {
    static let breathSeconds = 5

    let task: String
    let nextStep: String?
    let onBack: () -> Void
    let onPeek: (String) -> Void

    @State var breathing = false   // Screenshots starten direkt in der Atempause
    @State private var secondsLeft = WarningCard.breathSeconds
    @State private var step = ""
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        // Beide Stufen übereinander, damit das Fenster seine Größe nicht ändert
        ZStack {
            stage(warning, visible: !breathing)
            stage(pause, visible: breathing)
        }
        .overlayCardFrame()
        .onReceive(tick) { _ in
            if breathing, secondsLeft > 0 { secondsLeft -= 1 }
        }
    }

    private func stage(_ content: some View, visible: Bool) -> some View {
        content.opacity(visible ? 1 : 0).allowsHitTesting(visible).accessibilityHidden(!visible)
    }

    private var warning: some View {
        VStack(spacing: 16) {
            Text(loc("Go back!", "Geh zurück!", "Geri dön!"))
                .font(.system(size: 64, weight: .black)).foregroundStyle(.red)
            headline(loc("Focus on: ", "Kümmere dich um: ", "Odaklan: ") + task)
            note
            HStack(spacing: 12) {
                Button(loc("Quick look…", "Kurz raus…", "Kısa mola…")) {
                    secondsLeft = Self.breathSeconds
                    breathing = true
                }
                .buttonStyle(PillStyle(fill: .gray.opacity(0.35)))
                Button(loc("Back to my task", "Zurück zur Aufgabe", "Göreve dön"), action: onBack)
                    .buttonStyle(PillStyle(fill: .red))
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder private var note: some View {
        if let nextStep {
            Text(loc("Your next step: ", "Dein nächster Schritt: ", "Sıradaki adımın: ") + nextStep)
                .font(.title3.weight(.semibold)).multilineTextAlignment(.center)
        } else {
            Text(loc("This app isn’t part of this task.", "Diese App gehört nicht zu diesem Task.",
                     "Bu uygulama bu göreve ait değil."))
                .font(.title3).foregroundStyle(.primary.opacity(0.7))
        }
    }

    private var pause: some View {
        VStack(spacing: 16) {
            headline(loc("Breathe. Do you really need this now?", "Atme kurz. Brauchst du das jetzt wirklich?",
                         "Bir nefes al. Buna şimdi gerçekten ihtiyacın var mı?"))
            TextField(loc("Next step when you’re back (optional)", "Nächster Schritt, wenn du zurück bist (optional)",
                          "Dönünce sıradaki adım (isteğe bağlı)"), text: $step)
                .textFieldStyle(.plain).font(.title3)
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(.primary.opacity(0.1), in: Capsule())
            HStack(spacing: 12) {
                Button(loc("Stay on task", "Doch dranbleiben", "Görevde kal"), action: onBack)
                    .buttonStyle(PillStyle(fill: .green))
                Button(peekLabel) { onPeek(step) }
                    .buttonStyle(PillStyle(fill: .gray.opacity(secondsLeft > 0 ? 0.2 : 0.55)))
                    .disabled(secondsLeft > 0)
            }
            .padding(.top, 8)
        }
    }

    private var peekLabel: String {
        let label = loc("2 minutes off", "2 Minuten raus", "2 dakika mola")
        return secondsLeft > 0 ? "\(label) (\(secondsLeft))" : label
    }

    private func headline(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 28, weight: .semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }
}
