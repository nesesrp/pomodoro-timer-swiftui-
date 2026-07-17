import XCTest
@testable import PomodoroTimer

final class PomodoroTaskTests: XCTestCase {
    func testSaveAndLoadRoundTrips() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)
        let tasks = [PomodoroTask(title: "Write report"), PomodoroTask(title: "Review PR")]

        PomodoroTask.saveAllToDefaults(tasks, to: defaults)
        let loaded = PomodoroTask.loadAllFromDefaults(defaults)

        XCTAssertEqual(loaded, tasks)
    }

    func testLoadReturnsEmptyArrayWhenNothingStored() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)

        XCTAssertEqual(PomodoroTask.loadAllFromDefaults(defaults), [])
    }
}
