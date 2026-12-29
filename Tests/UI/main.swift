// Klicktest gegen die installierte App. Aufruf: uitest <Zielordner für Screenshots>
import AppKit
import ApplicationServices

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
var failures: [String] = []

func check(_ name: String, _ ok: Bool) {
    print("\(ok ? "PASS" : "FAIL") \(name)")
    if !ok { failures.append(name) }
}

func shot(_ name: String) {
    pause(0.8)
    run("/usr/sbin/screencapture", ["-x", out.appendingPathComponent("\(name).png").path])
}

@discardableResult
func run(_ path: String, _ arguments: [String]) -> Int32 {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: path)
    process.arguments = arguments
    do { try process.run() } catch { return -1 }
    process.waitUntilExit()
    return process.terminationStatus
}

func activate(_ name: String, wait: Double = 2) {
    run("/usr/bin/open", ["-a", name])
    pause(wait)
}

func frontmost() -> String {
    RunLoop.current.run(until: Date().addingTimeInterval(0.2))   // sonst bleibt der Wert alt
    return NSWorkspace.shared.frontmostApplication?.localizedName ?? ""
}

func sleepUntilCapture() {
    pause(2)
    Input.key(35, flags: [.maskControl, .maskAlternate])
    pause(1)
}

print("accessibility trusted: \(AXIsProcessTrusted())")
let history = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("StayFocused/history.json")
try? FileManager.default.removeItem(at: history)
run("/usr/bin/defaults", ["delete", "local.stayfocused"])
run("/usr/bin/defaults", ["write", "local.stayfocused", "language", "en"])

activate("Calculator")
activate("TextEdit")
activate("/Applications/StayFocused.app", wait: 4)
guard let running = NSRunningApplication.runningApplications(withBundleIdentifier: "local.stayfocused").first else {
    print("FAIL app not running")
    exit(1)
}
let ui = AXDriver(pid: running.processIdentifier)

// 1. Task anlegen
check("welcome panel opens", ui.wait("What are you working on") != nil)
check("focus task field", ui.click("What are you working on", role: "AXTextField"))
Input.type("Write essay")
check("select TextEdit", ui.click("TextEdit"))
shot("01-setup")
check("start task", ui.click("Let’s go"))
pause(2)
shot("02-running")

// 2. Warnung und "Zurück zur Aufgabe"
activate("Calculator", wait: 3)
check("warning appears", ui.wait("Go back!") != nil)
shot("03-warning")
check("back button", ui.click("Back to my task"))
pause(2)
check("back returns to TextEdit", frontmost() == "TextEdit")
check("warning gone", ui.find("Go back!") == nil)

// 3. Kurz raus
activate("Calculator", wait: 3)
check("quick look opens pause", ui.click("Quick look"))
check("breathing stage", ui.wait("Breathe") != nil)
check("type next step", ui.click("Next step when", role: "AXTextField"))
Input.type("finish intro")
shot("04-pause")
pause(5)
check("take break", ui.click("2 minutes off"))
check("warning hidden during break", ui.find("Go back!") == nil)
check("menu bar shows break", ui.wait("☕") != nil)

// 4. Gedanken parken (systemweites Kürzel)
Input.key(35, flags: [.maskControl, .maskAlternate])
check("capture opens by hotkey", ui.wait("What popped into your head") != nil)
Input.type("buy milk")
shot("05-capture")
Input.key(36)
check("capture closes", ui.find("What popped into your head") == nil)

// Zweimal öffnen (Kürzel, dann Knopf im Panel): es bleibt ein Feld
Input.key(35, flags: [.maskControl, .maskAlternate])
check("open panel while capturing", ui.click("Write essay", role: nil))
check("park button", ui.click("Park a thought"))
Input.type("call bank")
Input.key(36)
check("no stuck capture field", ui.find("What popped into your head") == nil)
pause(1)
check("focus returns after panel and capture", frontmost() == "Calculator")

// 5. Nach zwei Minuten kommt die Warnung zurück
pause(115)
check("warning returns after break", ui.wait("Go back!", seconds: 20) != nil)
check("shows next step", ui.find("finish intro") != nil)
shot("06-warning-again")
check("back again", ui.click("Back to my task"))

// 6. Panel über die Menüleiste und Task beenden
check("open panel from menu bar", ui.click("Write essay", role: nil))
check("panel shows parked count", ui.wait("(2)") != nil)
shot("07-panel-running")
check("end task", ui.click("End task"))
check("summary lists thoughts", ui.wait("buy milk") != nil && ui.find("Task ended") != nil)
shot("07b-task-ended")
check("close summary", ui.click("Done"))
let saved = (try? String(contentsOf: history, encoding: .utf8)) ?? ""
check("history has parked thought", saved.contains("buy milk"))
check("history has next step", saved.contains("finish intro"))
check("history has one break", saved.contains("\"peeks\":1"))
check("history counts two detours", saved.contains("\"distractions\":2"))

// 7. Spring-Radar ohne Task
Input.key(53)
for _ in 0..<5 {
    activate("Calculator", wait: 1.2)
    activate("TextEdit", wait: 1.2)
}
check("hop radar nudges", ui.wait("hopping around") != nil)
shot("08-radar")
check("dismiss nudge", ui.click("Not now"))
check("nudge gone", ui.find("hopping around") == nil)

// 8. Zeit läuft ab, während ein Gedanke erst halb getippt ist
activate("/Applications/StayFocused.app", wait: 3)
check("duration field", ui.click("25", role: "AXTextField"))
Input.key(0, flags: .maskCommand)
Input.type("1")
check("start short task", ui.click("Let’s go"))
sleepUntilCapture()
Input.type("half typed idea")
check("time runs out", ui.wait("Time’s up", seconds: 75) != nil)
check("unsent thought on summary", ui.find("half typed idea") != nil)
shot("08b-time-up")
check("close time-up card", ui.click("Done"))
check("unsent thought saved", (try? String(contentsOf: history, encoding: .utf8))?.contains("half typed idea") == true)

// 9. Historie und Einstellungen
activate("/Applications/StayFocused.app", wait: 3)
check("panel reopens", ui.wait("What are you working on") != nil)
check("open history", ui.click("History"))
check("history lists task", ui.wait("Write essay") != nil)
shot("09-history")
activate("/Applications/StayFocused.app", wait: 3)
check("open settings", ui.click("Settings"))
check("radar toggle present", ui.wait("Hop radar") != nil)
shot("10-settings")

if !failures.isEmpty { print("--- accessibility tree ---\n\(ui.dump())") }
running.terminate()
print(failures.isEmpty ? "UI test ok" : "UI test failed: \(failures.joined(separator: ", "))")
exit(failures.isEmpty ? 0 : 1)
