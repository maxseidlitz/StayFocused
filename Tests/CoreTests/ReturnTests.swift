import XCTest
@testable import Core

/// Rückkehr in die Aufgabe: nach Warnung, Auszeit oder langer Abwesenheit
final class ReturnTests: XCTestCase {
    private var engine = FocusEngine()
    private let session = makeSession()
    private let start = Date(timeIntervalSince1970: 0)

    override func setUp() {
        super.setUp()
        engine = FocusEngine()
        engine.begin(allowed: session.allowed, now: 0)
    }

    private func visit(_ app: AppRef?, at time: TimeInterval) {
        engine.activate(app)
        _ = engine.evaluate(session, now: time, warningVisible: false)
    }

    func testReturnOnlyAfterRealWarning() {
        visit(web, at: 1)
        visit(word, at: 1.2)
        XCTAssertNil(engine.takeHomecoming())
        XCTAssertTrue(engine.takeNewDetour())
        visit(word, at: 5)
        XCTAssertEqual(engine.takeHomecoming(), Homecoming(duringPeek: false))
        XCTAssertNil(engine.takeHomecoming())
        visit(word, at: 6)
        XCTAssertNil(engine.takeHomecoming())
    }

    func testReturnDuringAndAfterPeek() {
        XCTAssertTrue(engine.takeNewDetour())
        engine.startPeek(now: 10)
        visit(word, at: 20)
        XCTAssertEqual(engine.takeHomecoming(), Homecoming(duringPeek: true))
        XCTAssertTrue(engine.takeNewDetour())
        engine.startPeek(now: 30)
        visit(word, at: 500)
        XCTAssertEqual(engine.takeHomecoming(), Homecoming(duringPeek: false))
    }

    func testNeutralAppAndAllowingAreNoReturn() {
        XCTAssertTrue(engine.takeNewDetour())
        visit(nil, at: 1)
        XCTAssertNil(engine.takeHomecoming())
        engine.cancelDetour()
        visit(word, at: 2)
        XCTAssertNil(engine.takeHomecoming())
    }

    func testAwayDurationSpansOverlappingReasons() {
        XCTAssertNil(engine.setAway(.lock, true, at: start))
        XCTAssertNil(engine.setAway(.sleep, true, at: start.addingTimeInterval(100)))
        XCTAssertNil(engine.setAway(.sleep, false, at: start.addingTimeInterval(400)))
        XCTAssertEqual(engine.setAway(.lock, false, at: start.addingTimeInterval(600)), 600)
        XCTAssertNil(engine.setAway(.screen, false, at: start.addingTimeInterval(601)))
    }

    func testClockSetBackNeverGivesNegativeTime() {
        engine.setAway(.screen, true, at: start)
        XCTAssertEqual(engine.setAway(.screen, false, at: start.addingTimeInterval(-50)), 0)
    }

    func testNotedStepIsNotABreak() {
        var s = makeSession()
        s.noteStep(" outline ")
        s.noteStep("")
        XCTAssertEqual(s.nextStep, "outline")
        XCTAssertNil(s.peeks)
    }
}
