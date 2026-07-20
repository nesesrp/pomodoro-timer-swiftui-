import SwiftUI

struct TaskListView: View {
    @Binding var tasks: [PomodoroTask]
    @Binding var selectedTaskId: UUID?
    let history: PomodoroHistory
    let onAddTask: (String) -> Void
    let onDeleteTasks: (IndexSet) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.appLanguage) private var language
    @State private var newTaskTitle = ""

    var body: some View {
        VStack(spacing: 12) {
            Text(L10n.string(.tasksTitle, language: language))
                .font(.title2)
                .bold()

            HStack {
                TextField(L10n.string(.newTaskPlaceholder, language: language), text: $newTaskTitle)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(addTask)
                Button(L10n.string(.add, language: language), action: addTask)
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if tasks.isEmpty {
                Spacer()
                Text(L10n.string(.noTasksYet, language: language))
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                List {
                    ForEach($tasks) { $task in
                        HStack {
                            Button {
                                selectedTaskId = task.id
                            } label: {
                                Image(systemName: selectedTaskId == task.id ? "largecircle.fill.circle" : "circle")
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(task.title)

                                Stepper(value: Binding(
                                    get: { task.targetPomodoros ?? 0 },
                                    set: { task.targetPomodoros = $0 == 0 ? nil : $0 }
                                ), in: 0...20) {
                                    Text(task.targetPomodoros.map { L10n.string(.pomodoroGoal, language: language, $0) }
                                         ?? L10n.string(.noGoal, language: language))
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(history.progressLabel(for: task) ?? "\(history.pomodoroCount(forTask: task.id))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: onDeleteTasks)
                }
            }

            Button(L10n.string(.close, language: language)) { dismiss() }
        }
        .padding()
        .frame(width: 340, height: 420)
    }

    private func addTask() {
        onAddTask(newTaskTitle)
        newTaskTitle = ""
    }
}
