import XCTest
@testable import PomodoroTimer

final class SoundOptionTests: XCTestCase {
    func testDisplayNames() {
        XCTAssertEqual(SoundOption.none.displayName, "None")
        XCTAssertEqual(SoundOption.glass.displayName, "Glass")
        XCTAssertEqual(SoundOption.purr.displayName, "Purr")
    }

    func testSystemSoundNameIsNilForNoneOnly() {
        XCTAssertNil(SoundOption.none.systemSoundName)
        for option in SoundOption.allCases where option != .none {
            XCTAssertEqual(option.systemSoundName, option.rawValue)
        }
    }

    func testIdMatchesRawValue() {
        for option in SoundOption.allCases {
            XCTAssertEqual(option.id, option.rawValue)
        }
    }
}
