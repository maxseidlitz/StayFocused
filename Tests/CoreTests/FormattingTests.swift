import XCTest
@testable import Core

final class FormattingTests: LanguageTestCase {
    func testClockRoundsUp() {
        XCTAssertEqual(clock(1500), "25:00")
        XCTAssertEqual(clock(59.2), "01:00")
        XCTAssertEqual(clock(3661), "1:01:01")
    }

    func testReadablePerLanguage() {
        XCTAssertEqual(readable(42), "42 s")
        XCTAssertEqual(readable(3720), "1 h 2 min")
        language = .de
        XCTAssertEqual(readable(90), "1 min 30 s")
        language = .tr
        XCTAssertEqual(readable(3720), "1 sa 2 dk")
    }

    func testMenuTitleShortensLongNames() {
        XCTAssertEqual(menuTitle(task: "Lernen", remaining: 60), " Lernen · 01:00")
        let thirty = String(repeating: "a", count: 30)
        XCTAssertEqual(menuTitle(task: thirty, remaining: 1), " \(thirty) · 00:01")
        let long = String(repeating: "a", count: 31)
        XCTAssertEqual(menuTitle(task: long, remaining: 1), " \(String(repeating: "a", count: 29))… · 00:01")
    }

    func testSummaries() {
        var s = makeSession(planned: 120)
        s.add(30, app: word)
        s.add(10, app: web)
        s.distractions = 2
        XCTAssertEqual(doneSummary(s), "Focus 30 s · Distracted 10 s")
        let line = historySummary(s)
        XCTAssertTrue(line.hasSuffix(" · 40 s of 2 min 0 s · Focus 30 s"), line)
        s.recordReturn()
        s.recordReturn()
        XCTAssertTrue(historySummary(s).hasSuffix(" · Focus 30 s · 2× back on track"))
        s.returns = nil   // ältere Einträge behalten die alte Zeile
        XCTAssertTrue(historySummary(s).hasSuffix(" · Focus 30 s · 2× distracted"))
        language = .de
        XCTAssertTrue(historySummary(s).contains("40 s von 2 min 0 s"))
    }
}
