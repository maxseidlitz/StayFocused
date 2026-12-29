// Karte in der Mitte des Hinweises
import SwiftUI

// Eigener Stil: System-Buttons wirken im nicht aktiven Panel ausgegraut
private struct PillStyle: ButtonStyle {
    let fill: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold)).foregroundStyle(.white)
            .padding(.horizontal, 26).padding(.vertical, 11)
            .background(fill.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())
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
            buttons
        }
        .padding(40)
        .frame(width: 620)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 32))
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            if let secondary {
                Button(secondary, action: secondaryAction).buttonStyle(PillStyle(fill: .gray.opacity(0.35)))
            }
            Button(primary, action: action).buttonStyle(PillStyle(fill: tint))
        }
        .padding(.top, 8)
    }
}
