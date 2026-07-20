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

    func testSelectedTaskIdRoundTrips() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)
        let id = UUID()

        PomodoroTask.saveSelectedTaskId(id, to: defaults)
        XCTAssertEqual(PomodoroTask.loadSelectedTaskId(defaults), id)

        PomodoroTask.saveSelectedTaskId(nil, to: defaults)
        XCTAssertNil(PomodoroTask.loadSelectedTaskId(defaults))
    }

    func testDecodingLegacyTaskWithoutTargetPomodorosDefaultsToNil() throws {
        let legacyJSON = """
        [{"id":"\(UUID().uuidString)","title":"Old task"}]
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode([PomodoroTask].self, from: legacyJSON)

        XCTAssertEqual(decoded.first?.title, "Old task")
        XCTAssertNil(decoded.first?.targetPomodoros)
    }

    func testTargetPomodorosRoundTrips() {
        let defaults = UserDefaults(suiteName: #function)!
        defaults.removePersistentDomain(forName: #function)
        let tasks = [PomodoroTask(title: "Write report", targetPomodoros: 4)]

        PomodoroTask.saveAllToDefaults(tasks, to: defaults)
        let loaded = PomodoroTask.loadAllFromDefaults(defaults)

        XCTAssertEqual(loaded.first?.targetPomodoros, 4)
    }
}
