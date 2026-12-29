import XCTest
@testable import Core

final class ExtendTests: XCTestCase {
    func testExtensionContinuesTheSameSession() {
        var s = makeSession(planned: 100)
        s.park("milk")
        s.add(100, app: word)
        XCTAssertTrue(s.isFinished)
        let id = s.id
        s.extend(by: 600)
        XCTAssertEqual(s.id, id)
        XCTAssertEqual(s.planned, 700)
        XCTAssertEqual(s.remaining, 600)
        XCTAssertEqual(s.parked, ["milk"])
    }

    func testResumeKeepsReturnTargetAndForgetsDetour() {
        let allowed = [word, AppRef(id: "notes", name: "Notes")]
        var engine = FocusEngine()
        engine.begin(allowed: allowed, now: 0)
        engine.activate(allowed[1])
        _ = engine.evaluate(makeSession(allowed: allowed), now: 1, warningVisible: false)
        XCTAssertTrue(engine.takeNewDetour())
        engine.resume(allowed: allowed, now: 500)
        XCTAssertEqual(engine.returnTarget(allowed: allowed) { _ in true }, "notes")
        XCTAssertEqual(engine.takeElapsed(now: 501), 1)
        XCTAssertTrue(engine.takeNewDetour())
    }

    func testResumeWithoutEarlierAppUsesFirstAllowed() {
        var engine = FocusEngine()
        engine.resume(allowed: [word], now: 0)
        XCTAssertEqual(engine.lastAllowed, "word")
    }
}
