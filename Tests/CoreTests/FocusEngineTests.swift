import XCTest
@testable import Core

final class FocusEngineTests: XCTestCase {
    private var engine = FocusEngine()
    private let session = makeSession()

    override func setUp() {
        super.setUp()
        engine = FocusEngine()
        engine.begin(allowed: session.allowed, now: 1000)
    }

    private func evaluate(at time: TimeInterval, visible: Bool = false) -> Verdict {
        engine.evaluate(session, now: time, warningVisible: visible)
    }

    func testElapsedTimeSinceLastCall() {
        XCTAssertEqual(engine.takeElapsed(now: 1002), 2)
        XCTAssertEqual(engine.takeElapsed(now: 1005), 3)
    }

    func testPauseDoesNotCount() {
        engine.setAway(.screen, true)
        XCTAssertTrue(engine.isAway)
        XCTAssertNil(engine.takeElapsed(now: 2000))
        engine.setAway(.screen, false)
        XCTAssertEqual(engine.takeElapsed(now: 2001), 1)
    }

    func testAllReasonsMustEndExceptAfterUnlock() {
        engine.setAway(.sleep, true)
        engine.setAway(.screen, true)
        engine.setAway(.sleep, false)
        XCTAssertTrue(engine.isAway)
        engine.setAway(.lock, true)
        engine.setAway(.lock, false)
        XCTAssertFalse(engine.isAway)
    }

    func testWarnsOnlyAfterGracePeriod() {
        engine.activate(web)
        XCTAssertEqual(evaluate(at: 1000), .keep)
        XCTAssertEqual(evaluate(at: 1000.5), .keep)
        XCTAssertEqual(evaluate(at: 1000.9), .warn)
        XCTAssertEqual(evaluate(at: 1002, visible: true), .keep)
    }

    func testSwitchRestartAndReturnRestartGrace() {
        engine.activate(web)
        _ = evaluate(at: 1000)
        engine.activate(web)
        XCTAssertEqual(evaluate(at: 1001), .keep)
        engine.restartGrace()
        XCTAssertEqual(evaluate(at: 1002), .keep)
        engine.setAway(.user, true)
        engine.setAway(.user, false)
        XCTAssertEqual(evaluate(at: 1003), .keep)
        XCTAssertEqual(evaluate(at: 1004), .warn)
    }

    func testAllowedAndNeutralAppsHideWarning() {
        engine.activate(word)
        XCTAssertEqual(evaluate(at: 1001), .hide)
        XCTAssertEqual(engine.lastAllowed, "word")
        engine.activate(nil)
        XCTAssertNil(engine.current)
        XCTAssertEqual(evaluate(at: 1002), .hide)
    }

    func testNothingHappensWhenAwayOrIdle() {
        engine.activate(web)
        engine.setAway(.lock, true)
        XCTAssertEqual(evaluate(at: 1010), .keep)
        engine.setAway(.lock, false)
        XCTAssertEqual(engine.evaluate(nil, now: 1011, warningVisible: false), .keep)
    }

    func testMissedSwitch() {
        XCTAssertFalse(engine.missedSwitch(frontmostID: "web"))
        engine.activate(word)
        XCTAssertFalse(engine.missedSwitch(frontmostID: nil))
        XCTAssertFalse(engine.missedSwitch(frontmostID: "word"))
        XCTAssertTrue(engine.missedSwitch(frontmostID: "web"))
    }

    func testSaveEveryTenSeconds() {
        XCTAssertFalse(engine.takeSaveDue(now: 1010))
        XCTAssertTrue(engine.takeSaveDue(now: 1010.5))
        XCTAssertFalse(engine.takeSaveDue(now: 1011))
    }

    func testReturnTargetPrefersRunningApps() {
        let allowed = [word, web]
        XCTAssertEqual(engine.returnTarget(allowed: allowed) { $0 == "web" }, "web")
        XCTAssertEqual(engine.returnTarget(allowed: allowed) { _ in false }, "word")
        engine.activate(web)
        _ = engine.evaluate(makeSession(allowed: allowed), now: 1001, warningVisible: false)
        XCTAssertEqual(engine.returnTarget(allowed: allowed) { _ in true }, "web")
        XCTAssertEqual(engine.returnTarget(allowed: allowed) { $0 == "word" }, "word")
        XCTAssertNil(FocusEngine().returnTarget(allowed: []) { _ in true })
    }
}

final class FocusEngineRegressionTests: XCTestCase {
    func testReturnTargetSkipsRevokedApp() {
        var engine = FocusEngine()
        let session = makeSession()
        engine.begin(allowed: session.allowed, now: 0)
        let other = AppRef(id: "other", name: "Other")
        XCTAssertEqual(engine.returnTarget(allowed: [other], isRunning: { _ in true }), "other")
    }

    func testDetourCountsOnceUntilBackInAllowedApp() {
        var engine = FocusEngine()
        let session = makeSession()
        engine.begin(allowed: session.allowed, now: 0)
        XCTAssertTrue(engine.takeNewDetour())
        XCTAssertFalse(engine.takeNewDetour())
        engine.activate(session.allowed.first)
        _ = engine.evaluate(session, now: 1, warningVisible: false)
        XCTAssertTrue(engine.takeNewDetour())
    }

    func testMissedSwitchAfterNeutralApp() {
        var engine = FocusEngine()
        engine.activate(nil, frontmostID: "com.apple.Spotlight")
        XCTAssertTrue(engine.missedSwitch(frontmostID: "web"))
        XCTAssertFalse(engine.missedSwitch(frontmostID: "com.apple.Spotlight"))
    }
}
