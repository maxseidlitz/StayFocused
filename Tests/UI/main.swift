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

setvbuf(stdout, nil, _IONBF, 0)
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
check("panel shows returns", ui.wait("2× back on track") != nil)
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
check("history counts two returns", saved.contains("\"returns\":2"))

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

// 9. "+10 min": dieselbe Sitzung läuft weiter
check("+10 min", ui.click("+10 min"))
check("timer restarts", ui.wait("· 09:") != nil)
pause(1)
check("extension returns to TextEdit", frontmost() == "TextEdit")

// 10. App freigeben und wieder entziehen
check("open panel in extension", ui.click("Write essay", role: nil))
check("allow app button", ui.click("Allow app"))
check("allow Calculator", ui.click("Calculator"))
Input.key(53)
activate("Calculator", wait: 3)
check("allowed app does not warn", ui.find("Go back!") == nil)
check("open panel over Calculator", ui.click("Write essay", role: nil))
check("revoke Calculator", ui.click("Calculator"))
Input.key(53)
check("revoked app warns", ui.wait("Go back!") != nil)

// 11. "Doch dranbleiben" merkt sich den Schritt
check("quick look again", ui.click("Quick look"))
check("type step", ui.click("Next step when", role: "AXTextField"))
Input.type("send mail")
check("stay on task", ui.click("Stay on task"))
pause(2)
check("stay returns to TextEdit", frontmost() == "TextEdit")
check("open panel with step", ui.click("Write essay", role: nil))
check("panel shows next step", ui.wait("Next step: send mail") != nil)
shot("11-next-step")
check("step done", ui.click("Step done"))
check("step cleared", ui.find("send mail") == nil)
Input.key(53)

// 12. Zurück während "Kurz raus": Karte mit dem Schritt
activate("Calculator", wait: 3)
check("quick look before return", ui.click("Quick look"))
check("type step for return", ui.click("Next step when", role: "AXTextField"))
Input.type("call mum")
pause(5)
check("take second break", ui.click("2 minutes off"))
activate("TextEdit", wait: 2)
check("welcome back card", ui.wait("Welcome back") != nil && ui.find("call mum") != nil)
shot("12-welcome-back")
check("dismiss card", ui.click("Got it"))
check("card gone", ui.find("Welcome back") == nil)

// 13. Fünf Minuten gesperrt (Meldung wie vom System, ohne Sofortzustellung)
func postLock(_ name: String) {
    DistributedNotificationCenter.default().postNotificationName(
        Notification.Name(name), object: nil, userInfo: nil, deliverImmediately: false)
}
postLock("com.apple.screenIsLocked")
pause(305)
postLock("com.apple.screenIsUnlocked")
check("welcome back after lock", ui.wait("Welcome back") != nil)
shot("13-after-lock")
check("dismiss after lock", ui.click("Got it"))
check("open panel after lock", ui.click("Write essay", role: nil))
check("lock time did not count", ui.find("Write essay · 0") != nil)
check("end extended task", ui.click("End task"))
check("no +10 min after ending", ui.wait("Task ended") != nil && ui.find("+10 min") == nil)
check("close summary again", ui.click("Done"))
let extended = (try? String(contentsOf: history, encoding: .utf8)) ?? ""
check("history has longer plan", extended.contains("\"planned\":660"))
check("thought saved exactly once", extended.components(separatedBy: "half typed idea").count == 2)

// 14. Historie und Einstellungen
activate("/Applications/StayFocused.app", wait: 3)
check("panel reopens", ui.wait("What are you working on") != nil)
shot("09a-panel")
let button = ui.find("History", role: "AXButton")
print("note history button \(button.flatMap(ui.frame).map { "\($0)" } ?? "none"), front \(frontmost())")
check("open history", ui.click("History"))
shot("09b-after-click")
let listed = ui.wait("Write essay") != nil
check("history lists task", listed)
if !listed {
    print("--- accessibility tree --- (history missing)\n\(ui.dump())")
    print("note hidden \(running.isHidden)")
    let debug = (try? String(contentsOfFile: "/tmp/sfdbg.log", encoding: .utf8)) ?? "no log file"
    for line in debug.split(separator: "\n").suffix(12) { print("note SFDBG \(line.prefix(1100))") }
    activate("/Applications/StayFocused.app", wait: 3)
    print("note retry click \(ui.click("History")), lists \(ui.wait("Write essay") != nil)")
}
shot("09-history")
activate("/Applications/StayFocused.app", wait: 3)
check("open settings", ui.click("Settings"))
check("radar toggle present", ui.wait("Hop radar") != nil)
shot("10-settings")

// 15. Einstellungen wirken
func radarSetting() -> Bool? {
    CFPreferencesAppSynchronize("local.stayfocused" as CFString)
    return CFPreferencesCopyAppValue("radar" as CFString, "local.stayfocused" as CFString) as? Bool
}
check("radar switch off", ui.clickLastCheckbox() && radarSetting() == false)
check("radar switch on", ui.clickLastCheckbox() && radarSetting() == true)
check("language menu", ui.click("English", role: "AXPopUpButton"))
check("choose German", ui.click("Deutsch", role: "AXMenuItem"))
check("settings in German", ui.wait("Beim Mac-Start öffnen") != nil)
shot("15-german")
check("language menu again", ui.click("Deutsch", role: "AXPopUpButton"))
check("choose English", ui.click("English", role: "AXMenuItem"))
check("settings in English", ui.wait("Launch at login") != nil)

// 16. Eintrag aus der Historie löschen
func entries() -> Int {
    ((try? String(contentsOf: history, encoding: .utf8)) ?? "").components(separatedBy: "\"task\":").count - 1
}
let before = entries()
activate("/Applications/StayFocused.app", wait: 3)
check("open history again", ui.click("History"))
check("context menu on entry", ui.rightClick("Write essay"))
check("delete entry", ui.click("Delete", role: "AXMenuItem"))
pause(1)
check("entry deleted", entries() == before - 1)

if !failures.isEmpty { print("--- accessibility tree ---\n\(ui.dump())") }
running.terminate()
print(failures.isEmpty ? "UI test ok" : "UI test failed: \(failures.joined(separator: ", "))")
exit(failures.isEmpty ? 0 : 1)
