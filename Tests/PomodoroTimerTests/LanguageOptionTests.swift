import XCTest
@testable import PomodoroTimer

final class LanguageOptionTests: XCTestCase {
    func testRawValues() {
        XCTAssertEqual(LanguageOption.english.rawValue, "en")
        XCTAssertEqual(LanguageOption.turkish.rawValue, "tr")
        XCTAssertEqual(LanguageOption.system.rawValue, "system")
    }

    func testDisplayNames() {
        XCTAssertEqual(LanguageOption.system.displayName, "System")
        XCTAssertEqual(LanguageOption.english.displayName, "English")
        XCTAssertEqual(LanguageOption.turkish.displayName, "Türkçe")
    }

    func testResolvedIsIdentityForNonSystemOptions() {
        XCTAssertEqual(LanguageOption.english.resolved(), .english)
        XCTAssertEqual(LanguageOption.turkish.resolved(), .turkish)
    }

    func testResolvedSystemReturnsEnglishOrTurkish() {
        let resolved = LanguageOption.system.resolved()
        XCTAssertTrue(resolved == .english || resolved == .turkish)
    }
}
