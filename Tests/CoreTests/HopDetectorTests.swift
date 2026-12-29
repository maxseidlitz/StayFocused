import XCTest
@testable import Core

final class HopDetectorTests: XCTestCase {
    private func hop(_ detector: inout HopDetector, times: Int, from start: Double, every: Double) -> [Bool] {
        (0..<times).map { detector.record($0.isMultiple(of: 2) ? "a" : "b", now: start + Double($0) * every) }
    }

    func testNudgesAtThreshold() {
        var d = HopDetector()
        let results = hop(&d, times: 9, from: 0, every: 5)
        XCTAssertEqual(results.filter { $0 }.count, 1)
        XCTAssertEqual(results.last, true)
    }

    func testSlowSwitchingAndSameAppDoNotNudge() {
        var d = HopDetector()
        XCTAssertFalse(hop(&d, times: 30, from: 0, every: 30).contains(true))
        d.reset()
        XCTAssertFalse((0..<20).contains { d.record("a", now: 2000 + Double($0)) })
    }

    func testCooldownAfterNudge() {
        var d = HopDetector()
        XCTAssertTrue(hop(&d, times: 9, from: 0, every: 1).contains(true))
        XCTAssertFalse(hop(&d, times: 30, from: 100, every: 1).contains(true))
        d.reset()
        XCTAssertTrue(hop(&d, times: 9, from: 100 + HopDetector.cooldown, every: 1).contains(true))
    }
}
