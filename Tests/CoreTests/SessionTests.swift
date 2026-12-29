import XCTest
@testable import Core

final class SessionTests: XCTestCase {
    func testTimeIsSplitByPermission() {
        var s = makeSession()
        s.add(30, app: word)
        s.add(10, app: web)
        s.add(5, app: nil)
        XCTAssertEqual(s.focused, 30)
        XCTAssertEqual(s.distracted, 10)
        XCTAssertEqual(s.elapsed, 45)
        XCTAssertEqual(s.usage.map(\.total), [30, 10])
    }

    func testAllowingLaterCountsAsFocusFromThenOn() {
        var s = makeSession()
        s.add(10, app: web)
        s.toggleAllowed(web)
        s.add(20, app: web)
        XCTAssertEqual(s.focused, 20)
        XCTAssertEqual(s.distracted, 10)
    }

    func testToggleRemovesPermission() {
        var s = makeSession()
        XCTAssertTrue(s.isAllowed(word.id))
        s.toggleAllowed(word)
        XCTAssertFalse(s.isAllowed(word.id))
    }

    func testTimeStopsAtPlannedDuration() {
        var s = makeSession()
        s.add(-5, app: word)
        XCTAssertEqual(s.elapsed, 0)
        XCTAssertTrue(s.usage.isEmpty)
        XCTAssertFalse(s.isFinished)
        s.add(999, app: word)
        XCTAssertEqual(s.elapsed, 100)
        XCTAssertEqual(s.remaining, 0)
        XCTAssertTrue(s.isFinished)
        s.add(1, app: web)
        XCTAssertEqual(s.usage.count, 1)
    }
}
