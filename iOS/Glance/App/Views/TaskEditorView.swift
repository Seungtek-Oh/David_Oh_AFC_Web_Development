import SwiftData
import SwiftUI

/// Create or edit a task. Passing `nil` puts it in create mode.
struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @Query(sort: \TaskList.sortIndex) private var lists: [TaskList]

    let task: TaskItem?

    @State private var title = ""
    @State private var notes = ""
    @State private var hasDueDate = false
    @State private var dueDate = Date.now
    @State private var hasReminder = false
    @State private var reminderDate = Date.now
    @State private var priority: Priority = .none
    @State private var recurrence: Recurrence = .never
    @State private var isFlagged = false
    @State private var selectedListID: UUID?

    private var isEditing: Bool { task != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What needs doing?", text: $title, axis: .vertical)
                        .font(.headline)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(2...6)
                }

                Section("When") {
                    Toggle("Due date", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("Date", selection: $dueDate)
                            .datePickerStyle(.compact)

                        Toggle("Remind me", isOn: $hasReminder.animation())
                        if hasReminder {
                            DatePicker("Reminder", selection: $reminderDate)
                        }

                        Picker("Repeat", selection: $recurrence) {
                            ForEach(Recurrence.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                    }
                }

                Section("Details") {
                    Picker("Priority", selection: $priority) {
                        ForEach(Priority.allCases) { option in
                            Label(option.title, systemImage: option.symbolName).tag(option)
                        }
                    }

                    Picker("List", selection: $selectedListID) {
                        Text("None").tag(UUID?.none)
                        ForEach(lists) { list in
                            Label(list.name, systemImage: list.symbolName)
                                .tag(UUID?.some(list.id))
                        }
                    }

                    Toggle("Flagged", isOn: $isFlagged)
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
            .onChange(of: hasDueDate) { _, isOn in
                // A reminder without a due date has nothing to fire against.
                if !isOn { hasReminder = false }
            }
            .onChange(of: dueDate) { _, newValue in
                // Keep the reminder pinned to the due date until the user moves
                // it themselves.
                if hasReminder && !isEditing { reminderDate = newValue }
            }
        }
    }

    // MARK: - Loading and saving

    private func load() {
        guard let task else {
            // Sensible default for a brand-new task: next hour, on the hour.
            let calendar = Calendar.current
            let nextHour = calendar.date(bySetting: .minute, value: 0, of: .now.addingTimeInterval(3600)) ?? .now
            dueDate = nextHour
            reminderDate = nextHour
            selectedListID = lists.first?.id
            return
        }

        title = task.title
        notes = task.notes
        hasDueDate = task.dueDate != nil
        dueDate = task.dueDate ?? .now
        hasReminder = task.reminderDate != nil
        reminderDate = task.reminderDate ?? task.dueDate ?? .now
        priority = task.priority
        recurrence = task.recurrence
        isFlagged = task.isFlagged
        selectedListID = task.list?.id
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let list = lists.first { $0.id == selectedListID }
        let target: TaskItem

        if let task {
            target = task
        } else {
            target = TaskItem(title: trimmed)
            context.insert(target)
        }

        target.title = trimmed
        target.notes = notes
        target.dueDate = hasDueDate ? dueDate : nil
        target.reminderDate = (hasDueDate && hasReminder) ? reminderDate : nil
        target.priority = priority
        target.recurrence = hasDueDate ? recurrence : .never
        target.isFlagged = isFlagged
        target.list = list

        try? context.save()
        NotificationScheduler.reschedule(for: target)
        coordinator.refreshSnapshot(context: context)
        dismiss()
    }
}
