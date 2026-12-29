import XCTest
@testable import Core

final class HistoryTests: XCTestCase {
    func testSaveReplacesSameSessionAndDeletes() {
        let url = temporaryFile()
        defer { try? FileManager.default.removeItem(at: url) }
        var session = makeSession()
        var history = History(url: url)
        history.save(session)
        session.distractions = 2
        history.save(session)
        XCTAssertEqual(History(url: url).sessions.map(\.distractions), [2])
        history.delete(session.id)
        XCTAssertTrue(History(url: url).sessions.isEmpty)
    }

    func testUnreadableFileIsKept() throws {
        let url = temporaryFile()
        try Data("kaputt".utf8).write(to: url)
        XCTAssertTrue(History(url: url).sessions.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        let folder = url.deletingLastPathComponent().path
        let backups = try FileManager.default.contentsOfDirectory(atPath: folder)
            .filter { $0.hasPrefix(url.lastPathComponent + ".defekt-") }
        XCTAssertEqual(backups.count, 1)
    }
}
