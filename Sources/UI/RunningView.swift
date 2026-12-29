// Panel während eines Tasks: Restzeit und freigegebene Apps
import SwiftUI

struct RunningView: View {
    let controller: Controller
    let session: Session
    @State private var adding = false

    var body: some View {
        countdown
        Text(session.task).font(.title3.weight(.semibold)).multilineTextAlignment(.center).lineLimit(2)
        nextStep
        apps
        parkButton
        actions
    }

    private var countdown: some View {
        ZStack {
            Circle().stroke(.primary.opacity(0.1), lineWidth: 10)
            Circle().trim(from: 0, to: session.remaining / max(session.planned, 1))
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Text(clock(session.remaining))
                    .font(.system(size: 36, weight: .semibold, design: .rounded)).monospacedDigit()
                Text("\(session.distractions)× " + loc("distracted", "abgelenkt", "dağıldın"))
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .frame(width: 160, height: 160)
        .padding(.top, 6)
    }

    @ViewBuilder private var nextStep: some View {
        if let step = session.nextStep {
            let done = loc("Step done", "Schritt erledigt", "Adım tamam")
            HStack {
                Text(loc("Next step: ", "Nächster Schritt: ", "Sıradaki adım: ") + step)
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button { controller.clearNextStep() } label: { Image(systemName: "checkmark.circle") }
                    .buttonStyle(.plain).help(done).accessibilityLabel(done)
            }
        }
    }

    private var apps: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionCaption(adding ? loc("Allow an app", "App freigeben", "Uygulamaya izin ver")
                                  : loc("Allowed", "Freigegeben", "İzin verilenler"))
            if adding { addableList } else { allowedList }
        }
    }

    private var addableList: some View {
        let others = runningApps().filter { !session.isAllowed($0.id) }
        return AppList(count: others.count, content: AnyView(ForEach(others) { app in
            AppRow(app: app, symbol: "plus.circle", tint: .accentColor) {
                controller.toggle(app)
                adding = false
            }
        }))
    }

    private var allowedList: some View {
        AppList(count: session.allowed.count, content: AnyView(ForEach(session.allowed) { app in
            AppRow(app: app, symbol: "minus.circle", tint: .secondary) { controller.toggle(app) }
        }))
    }

    private var parkButton: some View {
        let count = session.parked?.count ?? 0
        return Button { controller.showCapture() } label: {
            Label(loc("Park a thought  ⌃⌥P", "Gedanken parken  ⌃⌥P", "Düşünce park et  ⌃⌥P")
                  + (count > 0 ? " (\(count))" : ""), systemImage: "tray.and.arrow.down")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
    }

    private var actions: some View {
        HStack {
            Button(adding ? loc("Back", "Zurück", "Geri") : loc("Allow app", "App freigeben", "İzin ver")) {
                adding.toggle()
            }
            if adding {
                Button(loc("Other app…", "Andere App…", "Başka uygulama…")) { controller.pickOther() }
            }
            Spacer()
            Button(loc("End task", "Task beenden", "Görevi bitir")) { controller.endTask() }
                .buttonStyle(.glassProminent).tint(.red)
        }
        .buttonStyle(.glass)
    }
}
