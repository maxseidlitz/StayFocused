// Bausteine der Historie
import SwiftUI

struct StatTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.system(.title3, design: .rounded).weight(.semibold)).foregroundStyle(tint)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct UsageRows: View {
    let usage: [AppUsage]

    var body: some View {
        ForEach(usage.byTotalTime) { u in
            HStack {
                Image(nsImage: appIcon(u.id)).resizable().frame(width: 18, height: 18)
                Text(u.name)
                Spacer()
                if u.focused > 0 { Text(readable(u.focused)).foregroundStyle(.green) }
                if u.distracted > 0 {
                    Text("\(readable(u.distracted)) " + loc("distracted", "abgelenkt", "dağınık"))
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

struct ParkedRows: View {
    let thoughts: [String]

    var body: some View {
        ForEach(Array(thoughts.enumerated()), id: \.offset) { _, thought in
            Label(thought, systemImage: "lightbulb")
                .textSelection(.enabled)
        }
    }
}
