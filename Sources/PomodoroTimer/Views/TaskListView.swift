import SwiftUI

struct TaskListView: View {
    @Binding var tasks: [PomodoroTask]
    @Binding var selectedTaskId: UUID?
    let history: PomodoroHistory
    let onAddTask: (String) -> Void
    let onDeleteTasks: (IndexSet) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var newTaskTitle = ""

    var body: some View {
        VStack(spacing: 12) {
            Text("Tasks")
                .font(.title2)
                .bold()

            HStack {
                TextField("New task", text: $newTaskTitle)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(addTask)
                Button("Add", action: addTask)
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if tasks.isEmpty {
                Spacer()
                Text("No tasks yet")
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                List {
                    ForEach(tasks) { task in
                        HStack {
                            Button {
                                selectedTaskId = task.id
                            } label: {
                                Image(systemName: selectedTaskId == task.id ? "largecircle.fill.circle" : "circle")
                            }
                            .buttonStyle(.plain)

                            Text(task.title)

                            Spacer()

                            Text("\(history.pomodoroCount(forTask: task.id))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: onDeleteTasks)
                }
            }

            Button("Close") { dismiss() }
        }
        .padding()
        .frame(width: 340, height: 420)
    }

    private func addTask() {
        onAddTask(newTaskTitle)
        newTaskTitle = ""
    }
}
