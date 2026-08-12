import SwiftData
import SwiftUI

/// The next two weeks, grouped by day. Empty days are skipped so scrolling
/// stays dense.
struct UpcomingView: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @Query(
        filter: #Predicate<TaskItem> { !$0.isCompleted },
        sort: [SortDescriptor(\TaskItem.dueDate)]
    )
    private var openTasks: [TaskItem]

    @State private var editingTask: TaskItem?

    var body: some View {
        NavigationStack {
            List {
                if days.isEmpty {
                    ContentUnavailableView(
                        "Clear for two weeks",
                        systemImage: "calendar.badge.checkmark",
                        description: Text("Tasks with a due date and synced calendar events show up here.")
                    )
                }

                ForEach(days) { day in
                    Section(day.date.agendaDayLabel) {
                        ForEach(day.entries) { entry in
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
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Upcoming")
            .refreshable { await coordinator.sync(context: context) }
            .sheet(item: $editingTask) { task in
                TaskEditorView(task: task)
            }
        }
    }

    private var days: [AgendaDay] {
        let snapshot = WidgetSnapshot(
            generatedAt: .now,
            tasks: openTasks.map(TaskSnapshot.init(task:)),
            events: coordinator.events,
            lastSyncError: coordinator.lastError
        )
        return AgendaBuilder.days(from: snapshot, spanning: 14)
    }
}
