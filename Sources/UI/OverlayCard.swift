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

struct OverlayCard: View {
    let headline: String, task: String, note: String
    let tint: Color
    let primary: String
    let action: () -> Void
    let secondary: String?
    let secondaryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(headline).font(.system(size: 64, weight: .black)).foregroundStyle(tint)
            Text(loc("Focus on: ", "Kümmere dich um: ", "Odaklan: ") + task)
                .font(.system(size: 28, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(note).font(.title3).foregroundStyle(.primary.opacity(0.7))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            buttons
        }
        .overlayCardFrame()
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            if let secondary {
                Button(secondary, action: secondaryAction).buttonStyle(PillStyle.quiet)
            }
            Button(primary, action: action).buttonStyle(PillStyle(fill: tint))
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
