import SwiftUI
import XCTest
@testable import PomodoroTimer

final class ThemePreferenceTests: XCTestCase {
    func testColorSchemeMapping() {
        XCTAssertNil(ThemePreference.system.colorScheme)
        XCTAssertEqual(ThemePreference.light.colorScheme, .light)
        XCTAssertEqual(ThemePreference.dark.colorScheme, .dark)
    }

    func testIdMatchesRawValue() {
        for theme in ThemePreference.allCases {
            XCTAssertEqual(theme.id, theme.rawValue)
        }
    }

    func testCodableRoundTrip() throws {
        let data = try JSONEncoder().encode(ThemePreference.dark)
        let decoded = try JSONDecoder().decode(ThemePreference.self, from: data)
        XCTAssertEqual(decoded, .dark)
    }
}
