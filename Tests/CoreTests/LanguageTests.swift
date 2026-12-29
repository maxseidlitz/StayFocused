import XCTest
@testable import Core

final class LanguageTests: LanguageTestCase {
    func testSystemLanguagePicksFirstSupported() {
        XCTAssertEqual(systemLanguage(["de-DE", "en-US"]), .de)
        XCTAssertEqual(systemLanguage(["fr-FR", "tr-TR"]), .tr)
        XCTAssertEqual(systemLanguage(["fr-FR"]), .en)
        XCTAssertEqual(systemLanguage([]), .en)
    }

    func testNamesAndLocales() {
        XCTAssertEqual(Language.allCases.map(\.name), ["English", "Deutsch", "Türkçe"])
        XCTAssertEqual(Language.allCases.map(\.locale.identifier), ["en", "de", "tr"])
    }

    func testLocFollowsCurrentLanguage() {
        for (lang, expected) in [(Language.en, "a"), (.de, "b"), (.tr, "c")] {
            language = lang
            XCTAssertEqual(loc("a", "b", "c"), expected)
        }
    }

    func testChosenLanguageReadsDefaults() {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: "language")
        defer { defaults.set(before, forKey: "language") }
        defaults.set("tr", forKey: "language")
        XCTAssertEqual(chosenLanguage, .tr)
        defaults.removeObject(forKey: "language")
        XCTAssertNil(chosenLanguage)
    }
}
