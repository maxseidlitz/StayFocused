import XCTest
@testable import Core

final class StatisticsTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private let now = Date(timeIntervalSince1970: 1_000_000 * 86_400 / 1000)

    private func session(daysAgo: Int, app: AppRef, seconds: TimeInterval) -> Session {
        var s = makeSession(task: "\(daysAgo)")
        s.start = now.addingTimeInterval(TimeInterval(-daysAgo * 86_400))
        s.add(seconds, app: app)
        return s
    }

    func testRecentFiltersByDayAndSortsNewestFirst() {
        let list = [6, 0, 7, 40].map { session(daysAgo: $0, app: word, seconds: 1) }
        func tasks(_ days: Int) -> [String] {
            list.recent(days: days, now: now, calendar: calendar).map(\.task)
        }
        XCTAssertEqual(tasks(1), ["0"])
        XCTAssertEqual(tasks(7), ["0", "6"])
        XCTAssertEqual(tasks(30), ["0", "6", "7"])
        XCTAssertEqual(tasks(0), ["0", "6", "7", "40"])
    }

    func testTotalsPerApp() {
        let list = [
            session(daysAgo: 0, app: word, seconds: 10),
            session(daysAgo: 1, app: word, seconds: 5),
            session(daysAgo: 1, app: web, seconds: 30),
        ]
        XCTAssertEqual(list.totalFocused, 15)
        XCTAssertEqual(list.totalDistracted, 30)
        XCTAssertEqual(list.appTotals.byTotalTime.map(\.id), ["web", "word"])
        XCTAssertEqual(list.appTotals.byTotalTime.map(\.total), [30, 15])
    }
}
