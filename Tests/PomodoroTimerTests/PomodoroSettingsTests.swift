import XCTest
@testable import PomodoroTimer

final class PomodoroSettingsTests: XCTestCase {
    func testDecodingLegacyJSONWithoutNewFieldsUsesDefaults() throws {
        let legacyJSON = """
        {
            "workDuration": 1500,
            "shortBreakDuration": 300,
            "longBreakDuration": 900,
            "sessionsBeforeLongBreak": 4
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(PomodoroSettings.self, from: legacyJSON)

        XCTAssertEqual(decoded.workDuration, 1500)
        XCTAssertEqual(decoded.soundOption, .glass)
        XCTAssertEqual(decoded.autoStartNextSession, false)
    }

    func testRoundTripPreservesNewFields() throws {
        var settings = PomodoroSettings()
        settings.soundOption = .pop
        settings.autoStartNextSession = true

        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(PomodoroSettings.self, from: data)

        XCTAssertEqual(decoded.soundOption, .pop)
        XCTAssertEqual(decoded.autoStartNextSession, true)
    }
}
