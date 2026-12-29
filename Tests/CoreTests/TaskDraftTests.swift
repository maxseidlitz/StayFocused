import XCTest
@testable import Core

final class TaskDraftTests: XCTestCase {
    private func draft(task: String = " Lernen ", minutes: Int = 25, selected: Set<String> = ["web"]) -> TaskDraft {
        TaskDraft(task: task, minutes: minutes, open: [word], closed: [web], selected: selected)
    }

    func testChosenNameAndValidity() {
        XCTAssertEqual(draft().chosen, [web])
        XCTAssertEqual(draft().name, "Lernen")
        XCTAssertTrue(draft().isValid)
        XCTAssertFalse(draft(task: "  ").isValid)
        XCTAssertFalse(draft(minutes: 0).isValid)
        XCTAssertFalse(draft(selected: []).isValid)
    }

    func testMinutesAreCapped() {
        XCTAssertEqual(draft(minutes: 45).plannedMinutes, 45)
        XCTAssertEqual(draft(minutes: 10_000).plannedMinutes, 720)
    }

    func testRecentAppsRoundTrip() throws {
        let suite = "StayFocusedTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(RecentApps.load(from: defaults), [])
        RecentApps.save([word, web], to: defaults)
        XCTAssertEqual(RecentApps.load(from: defaults), [word, web])
    }

    func testNotOpenAndAdding() {
        XCTAssertEqual(RecentApps.notOpen([word, web], open: [word]), [web])
        XCTAssertEqual(RecentApps.adding(word, to: [word, web]), [web, word])
    }
}
