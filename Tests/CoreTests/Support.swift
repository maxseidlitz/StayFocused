import Foundation
import XCTest
@testable import Core

let word = AppRef(id: "word", name: "Word")
let web = AppRef(id: "web", name: "Safari")

func makeSession(planned: TimeInterval = 100, allowed: [AppRef] = [word], task: String = "Lernen") -> Session {
    Session(task: task, planned: planned, allowed: allowed)
}

func temporaryFile() -> URL {
    URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("\(UUID().uuidString).json")
}

/// Stellt nach jedem Test die Sprache wieder her
class LanguageTestCase: XCTestCase {
    private var previous = language

    override func setUp() {
        super.setUp()
        previous = language
        language = .en
    }

    override func tearDown() {
        language = previous
        super.tearDown()
    }
}
