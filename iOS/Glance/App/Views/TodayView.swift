import SwiftData
import SwiftUI

/// The merged agenda for today: overdue tasks first, then events and tasks
/// interleaved in the order they happen. This is the in-app twin of the
/// Lock Screen widget, and it reads from the same `AgendaBuilder`.
struct TodayView: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @Query(
        filter: #Predicate<TaskItem> { !$0.isCompleted },
        sort: [SortDescriptor(\TaskItem.dueDate), SortDescriptor(\TaskItem.sortIndex)]
    )
    private var openTasks: [TaskItem]

    @State private var editingTask: TaskItem?
    @State private var isPresentingNewTask = false

    var body: some View {
        NavigationStack {
            List {
                if !overdue.isEmpty {
                    Section {
                        ForEach(overdue) { task in
                            TaskRow(task: task, onEdit: { editingTask = task })
                        }
                    } header: {
                        Label("Overdue", systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    if todayEntries.isEmpty {
                        ContentUnavailableView(
                            "Nothing scheduled",
                            systemImage: "checkmark.circle",
                            description: Text("Add a task, or connect a calendar in Settings.")
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(todayEntries) { entry in
                            row(for: entry)
                        }
                    }
                } header: {
                    HStack {
                        Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        Spacer()
                        progressLabel
                    }
                }

                if !unscheduled.isEmpty {
                    Section("No date") {
                        ForEach(unscheduled) { task in
                            TaskRow(task: task, onEdit: { editingTask = task })
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingNewTask = true
                    } label: {
                        Label("New Task", systemImage: "plus.circle.fill")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if coordinator.isSyncing {
                        ProgressView()
                    }
                }
            }
            .refreshable {
                await coordinator.sync(context: context)
            }
            .sheet(isPresented: $isPresentingNewTask) {
                TaskEditorView(task: nil)
            }
            .sheet(item: $editingTask) { task in
                TaskEditorView(task: task)
            }
        }
    }

    // MARK: - Data

    /// Both the events and the task list come from the snapshot the widget
    /// reads, so what you see here is exactly what the Lock Screen shows.
    private var snapshot: WidgetSnapshot {
        WidgetSnapshot(
            generatedAt: .now,
            tasks: openTasks.map(TaskSnapshot.init(task:)),
            events: coordinator.events,
            lastSyncError: coordinator.lastError
        )
    }

    private var todayEntries: [AgendaEntry] {
        AgendaBuilder.entries(for: .now, from: snapshot)
    }

    private var overdue: [TaskItem] {
        openTasks.filter(\.isOverdue)
    }

    private var unscheduled: [TaskItem] {
        openTasks.filter { $0.dueDate == nil }
    }

    private var progressLabel: some View {
        let progress = AgendaBuilder.todayProgress(from: snapshot)
        return Group {
            if progress.total > 0 {
                Text("\(progress.completed)/\(progress.total)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func row(for entry: AgendaEntry) -> some View {
        switch entry {
        case .task(let snapshot):
            if let task = openTasks.first(where: { $0.id == snapshot.id }) {
                TaskRow(task: task, onEdit: { editingTask = task })
            }
        case .event(let event):
            EventRow(event: event)
        }
    }
}

extension TaskSnapshot {
    /// Bridges a live SwiftData object into the value type the agenda code and
    /// the widget both speak.
    init(task: TaskItem) {
        self.init(
            id: task.id,
            title: task.title,
            dueDate: task.dueDate,
            isCompleted: task.isCompleted,
            isFlagged: task.isFlagged,
            priorityRaw: task.priorityRaw,
            listName: task.list?.name,
            listColorHex: task.list?.colorHex,
            hasReminder: task.reminderDate != nil
        )
    }
}
