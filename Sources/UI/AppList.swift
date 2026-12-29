// App-Zeilen und scrollbare Liste
import SwiftUI

func appIcon(_ bundleID: String) -> NSImage {
    guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
        return NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil) ?? NSImage()
    }
    return NSWorkspace.shared.icon(forFile: url.path)
}

struct AppRow: View {
    let app: AppRef
    let symbol: String
    let tint: Color
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(nsImage: appIcon(app.id)).resizable().frame(width: 22, height: 22)
                Text(app.name).lineLimit(1)
                Spacer()
                Image(systemName: symbol).foregroundStyle(tint)
            }
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(.primary.opacity(hover ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 9))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
    }
}

struct AppList: View {
    let count: Int
    let content: AnyView
    var body: some View {
        ScrollView { VStack(spacing: 1) { content }.padding(5) }
            .frame(height: min(CGFloat(max(count, 1)) * 33 + 10, 274))
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct SectionCaption: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
    }
}
