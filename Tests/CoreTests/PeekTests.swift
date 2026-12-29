import XCTest
@testable import Core

final class PeekTests: XCTestCase {
    private var engine = FocusEngine()
    private let session = makeSession()

    override func setUp() {
        super.setUp()
        engine = FocusEngine()
        engine.begin(allowed: session.allowed, now: 0)
        engine.activate(web)
    }

    private func evaluate(at time: TimeInterval) -> Verdict {
        engine.evaluate(session, now: time, warningVisible: false)
    }

    func testPeekHidesWarningUntilItExpires() {
        engine.startPeek(now: 10)
        XCTAssertEqual(evaluate(at: 11), .hide)
        XCTAssertEqual(engine.peekRemaining(now: 70), 60)
        XCTAssertEqual(evaluate(at: 130), .keep)
        XCTAssertNil(engine.peekRemaining(now: 130))
        XCTAssertEqual(evaluate(at: 131), .warn)
    }

    func testBreakDoesNotCountAsSecondDetour() {
        XCTAssertTrue(engine.takeNewDetour())
        engine.startPeek(now: 10)
        XCTAssertEqual(evaluate(at: 131), .keep)
        XCTAssertFalse(engine.takeNewDetour())
    }

    func testReturningToTaskEndsPeek() {
        engine.startPeek(now: 10)
        engine.activate(session.allowed.first)
        _ = evaluate(at: 11)
        XCTAssertNil(engine.peekRemaining(now: 12))
    }

    func testRecordPeekKeepsLastNonEmptyStep() {
        var s = makeSession()
        s.recordPeek(nextStep: "  write intro ")
        s.recordPeek(nextStep: "   ")
        XCTAssertEqual(s.peeks, 2)
        XCTAssertEqual(s.nextStep, "write intro")
    }

    func testMenuTitleShowsPeek() {
        XCTAssertEqual(menuTitle(task: "Essay", remaining: 60, peek: 90), " Essay · 01:00 · ☕ 01:30")
    }

    func testOldHistoryWithoutNewFieldsStillDecodes() throws {
        let json = #"[{"id":"9E2B1C3A-0000-0000-0000-000000000000","task":"t","start":0,"planned":60,"#
            + #""elapsed":1,"distractions":0,"allowed":[],"usage":[]}]"#
        let list = try JSONDecoder().decode([Session].self, from: Data(json.utf8))
        XCTAssertNil(list.first?.peeks)
        XCTAssertNil(list.first?.returns)
    }
}
