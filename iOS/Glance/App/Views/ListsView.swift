import SwiftData
import SwiftUI

struct ListsView: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @Query(sort: \TaskList.sortIndex) private var lists: [TaskList]

    @State private var newListName = ""
    @State private var isAddingList = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(lists) { list in
                    NavigationLink {
                        TaskListDetailView(list: list)
                    } label: {
                        HStack {
                            Image(systemName: list.symbolName)
                                .foregroundStyle(Color(hex: list.colorHex))
                                .frame(width: 28)
                            Text(list.name)
                            Spacer()
                            Text("\(list.openTasks.count)")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("Lists")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isAddingList = true } label: {
                        Label("New List", systemImage: "plus")
                    }
                }
            }
            .alert("New List", isPresented: $isAddingList) {
                TextField("Name", text: $newListName)
                Button("Cancel", role: .cancel) { newListName = "" }
                Button("Create", action: addList)
            }
        }
    }

    private func addList() {
        let trimmed = newListName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let palette = ["5A6FD9", "E08A3C", "3FA796", "C64B6B", "7B5EA7", "4A9E5C"]
        let list = TaskList(
            name: trimmed,
            colorHex: palette[lists.count % palette.count],
            sortIndex: lists.count
        )
        context.insert(list)
        try? context.save()
        newListName = ""
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let list = lists[index]
            // Cancel reminders before the cascade delete takes the tasks with it.
            for task in list.tasks {
                NotificationScheduler.cancel(for: task.id)
            }
            context.delete(list)
        }
        try? context.save()
        coordinator.refreshSnapshot(context: context)
    }
}

/// Every task in one list, open items above completed ones.
struct TaskListDetailView: View {
    @Environment(\.modelContext) private var context
    let list: TaskList

    @State private var editingTask: TaskItem?
    @State private var isPresentingNewTask = false

    var body: some View {
        List {
            Section {
                ForEach(openTasks) { task in
                    TaskRow(task: task, onEdit: { editingTask = task })
                }
            }

            if !completedTasks.isEmpty {
                Section("Completed") {
                    ForEach(completedTasks) { task in
                        TaskRow(task: task, onEdit: { editingTask = task })
                    }
                }
            }
        }
        .navigationTitle(list.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { isPresentingNewTask = true } label: {
                    Label("New Task", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $isPresentingNewTask) {
            TaskEditorView(task: nil)
        }
        .sheet(item: $editingTask) { task in
            TaskEditorView(task: task)
        }
    }

    private var openTasks: [TaskItem] {
        list.tasks
            .filter { !$0.isCompleted }
            .sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    private var completedTasks: [TaskItem] {
        list.tasks
            .filter(\.isCompleted)
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }
}
