import XCTest
@testable import Core

final class ParkTests: XCTestCase {
    func testParkTrimsAndIgnoresEmpty() {
        var s = makeSession()
        s.park("  call mum ")
        s.park("   ")
        XCTAssertEqual(s.parked, ["call mum"])
    }

    func testParkedListIsCapped() {
        language = .en
        XCTAssertEqual(parkedList([]), "")
        XCTAssertEqual(parkedList(["a", "b", "c"], limit: 2), "\n\nParked thoughts:\n• a\n• b\n+ 1")
    }
}
