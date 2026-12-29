import XCTest
@testable import Core

final class AppRulesTests: XCTestCase {
    func testTrackedAppIgnoresNeutralAndOwn() {
        XCTAssertEqual(trackedApp(id: "web", name: "Safari", ownID: "me"), web)
        XCTAssertEqual(trackedApp(id: "web", name: nil, ownID: "me")?.name, "web")
        XCTAssertNil(trackedApp(id: nil, name: "x", ownID: "me"))
        XCTAssertNil(trackedApp(id: "me", name: "x", ownID: "me"))
        XCTAssertTrue(neutralApps.contains("com.apple.Spotlight"))
        XCTAssertNil(trackedApp(id: "com.apple.loginwindow", name: "x", ownID: "me"))
    }

    func testShouldHideOnlyForeignAppsDuringSession() {
        let s = makeSession()
        XCTAssertTrue(shouldHide("web", session: s, ownID: "me"))
        XCTAssertFalse(shouldHide("word", session: s, ownID: "me"))
        XCTAssertFalse(shouldHide("me", session: s, ownID: "me"))
        XCTAssertFalse(shouldHide(nil, session: s, ownID: "me"))
        XCTAssertFalse(shouldHide("web", session: nil, ownID: "me"))
    }

    func testOrderedByWindowThenName() {
        let apps = [
            OpenApp(ref: AppRef(id: "z", name: "zed"), windowRank: .max),
            OpenApp(ref: AppRef(id: "a", name: "Atom"), windowRank: .max),
            OpenApp(ref: web, windowRank: 2),
            OpenApp(ref: word, windowRank: 1),
        ]
        XCTAssertEqual(orderedByWindow(apps).map(\.id), ["word", "web", "a", "z"])
    }

    func testDisplayNameAndAutostart() {
        XCTAssertEqual(appDisplayName("Notes.app"), "Notes")
        XCTAssertTrue(shouldEnableAutostart(bundlePath: "/Applications/StayFocused.app", alreadySet: false))
        XCTAssertFalse(shouldEnableAutostart(bundlePath: "/Applications/StayFocused.app", alreadySet: true))
        XCTAssertFalse(shouldEnableAutostart(bundlePath: "/Volumes/StayFocused/StayFocused.app", alreadySet: false))
    }
}
