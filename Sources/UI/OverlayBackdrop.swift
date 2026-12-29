// Abgedunkelter Hintergrund mit Rahmen und Task-Namen
import SwiftUI

struct OverlayBackdrop: View {
    let tint: Color
    let task: String

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
            Rectangle().strokeBorder(tint, lineWidth: 14)
            VStack {
                banner
                Spacer()
                banner
            }
            .padding(.vertical, 60)
        }
        .ignoresSafeArea()
    }

    private var banner: some View {
        Text(task.uppercased(with: language.locale))
            .font(.system(size: 40, weight: .heavy))
            .lineLimit(1)
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 40)
    }
}
