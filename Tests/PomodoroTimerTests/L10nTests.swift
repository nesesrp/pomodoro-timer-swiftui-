import XCTest
@testable import PomodoroTimer

final class L10nTests: XCTestCase {
    func testSessionTitleDiffersByLanguage() {
        XCTAssertEqual(L10n.sessionTitle(.work, language: .english), "Focus")
        XCTAssertEqual(L10n.sessionTitle(.work, language: .turkish), "Odak")
    }

    func testFormattedStringSubstitutesArguments() {
        XCTAssertEqual(L10n.string(.completedPomodoros, language: .english, 3), "Completed Pomodoros: 3")
        XCTAssertEqual(L10n.string(.completedPomodoros, language: .turkish, 3), "Tamamlanan Pomodoro: 3")
    }

    func testSystemLanguageResolvesToEnglishOrTurkish() {
        let resolved = LanguageOption.system.resolved()
        XCTAssertTrue(resolved == .english || resolved == .turkish)
    }
}
