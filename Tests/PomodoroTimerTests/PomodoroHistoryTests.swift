import XCTest
@testable import PomodoroTimer

final class PomodoroHistoryTests: XCTestCase {
    func testRecordCompletionAddsDate() {
        var history = PomodoroHistory()
        history.recordCompletion(at: Date())
        XCTAssertEqual(history.completedSessions.count, 1)
    }

    func testPruneRemovesEntriesOlderThanRetention() {
        var history = PomodoroHistory()
        let calendar = Calendar.current
        let oldDate = calendar.date(byAdding: .day, value: -100, to: Date())!
        history.recordCompletion(at: oldDate)
        history.recordCompletion(at: Date())
        XCTAssertEqual(history.completedSessions.count, 1)
    }

    func testDailyCountsBucketsByDay() {
        var history = PomodoroHistory()
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        history.recordCompletion(at: today)
        history.recordCompletion(at: today)
        history.recordCompletion(at: yesterday)

        let counts = history.dailyCounts(lastDays: 7)
        XCTAssertEqual(counts.count, 7)
        XCTAssertEqual(counts.last?.count, 2)
        XCTAssertEqual(counts[counts.count - 2].count, 1)
    }

    func testWeeklyCountsBucketsByWeek() {
        var history = PomodoroHistory()
        history.recordCompletion(at: Date())
        history.recordCompletion(at: Date())

        let counts = history.weeklyCounts(lastWeeks: 4)
        XCTAssertEqual(counts.count, 4)
        XCTAssertEqual(counts.last?.count, 2)
    }

    func testPomodoroCountForTaskFiltersByTaskId() {
        var history = PomodoroHistory()
        let taskA = UUID()
        let taskB = UUID()
        history.recordCompletion(taskId: taskA)
        history.recordCompletion(taskId: taskA)
        history.recordCompletion(taskId: taskB)
        history.recordCompletion(taskId: nil)

        XCTAssertEqual(history.pomodoroCount(forTask: taskA), 2)
        XCTAssertEqual(history.pomodoroCount(forTask: taskB), 1)
    }

    func testProgressLabelReflectsCompletedAgainstTarget() {
        var history = PomodoroHistory()
        let task = PomodoroTask(title: "Write report", targetPomodoros: 4)
        history.recordCompletion(taskId: task.id)
        history.recordCompletion(taskId: task.id)

        XCTAssertEqual(history.progressLabel(for: task), "2/4")
    }

    func testProgressLabelIsNilWithoutGoal() {
        let history = PomodoroHistory()
        let task = PomodoroTask(title: "No goal")

        XCTAssertNil(history.progressLabel(for: task))
    }

    func testCompletedTodayCountsOnlyTodaysSessions() {
        var history = PomodoroHistory()
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date())!
        history.recordCompletion(at: Date())
        history.recordCompletion(at: Date())
        history.recordCompletion(at: yesterday)

        XCTAssertEqual(history.completedToday(), 2)
    }

    func testCompletedTodayIsZeroWithNoSessions() {
        let history = PomodoroHistory()
        XCTAssertEqual(history.completedToday(), 0)
    }
}
