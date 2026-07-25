import XCTest
@testable import PomodoroTimer

final class SessionTypeTests: XCTestCase {
    func testDefaultDurations() {
        XCTAssertEqual(SessionType.work.defaultDuration, 25 * 60)
        XCTAssertEqual(SessionType.shortBreak.defaultDuration, 5 * 60)
        XCTAssertEqual(SessionType.longBreak.defaultDuration, 15 * 60)
    }
}
