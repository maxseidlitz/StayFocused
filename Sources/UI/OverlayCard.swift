// Karte in der Mitte des Hinweises ("Zeit um"); die Warnung steht in WarningCard
import SwiftUI

// Eigener Stil: System-Buttons wirken im nicht aktiven Panel ausgegraut
struct PillStyle: ButtonStyle {
    let fill: Color
    var text: Color = .white
    @Environment(\.isEnabled) private var isEnabled

    /// Zweitknopf: dunkle Schrift im hellen, helle im dunklen Modus
    static let quiet = PillStyle(fill: .primary.opacity(0.12), text: .primary)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold)).foregroundStyle(text)
            .padding(.horizontal, 26).padding(.vertical, 11)
            .background(fill.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
            .opacity(isEnabled ? 1 : 0.45)
            .contentShape(Capsule())
    }
}

/// Was auf der Abschlusskarte steht
struct DoneText {
    let headline: String
    let task: String
    let summary: String
}

struct OverlayCard: View {
    let text: DoneText
    let onExtend: (() -> Void)?   // nur wenn die Zeit abgelaufen ist
    let onNew: () -> Void
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(text.headline).font(.system(size: 64, weight: .black)).foregroundStyle(.green)
            Text(text.task)
                .font(.system(size: 28, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(text.summary).font(.title3).foregroundStyle(.primary.opacity(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            buttons
        }
        .overlayCardFrame()
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            if let onExtend {
                Button(loc("+10 min", "+10 Min.", "+10 dk"), action: onExtend).buttonStyle(PillStyle.quiet)
            }
            Button(loc("New task", "Neuer Task", "Yeni görev"), action: onNew).buttonStyle(PillStyle.quiet)
            Button(loc("Done", "Fertig", "Tamam"), action: onDone).buttonStyle(PillStyle(fill: .green))
        }
        .padding(.top, 8)
    }
}

extension View {
    func overlayCardFrame() -> some View {
        padding(40)
            .frame(width: 620)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 32))
    }
}
