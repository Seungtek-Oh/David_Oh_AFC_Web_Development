import SwiftData
import SwiftUI

/// A single task line: checkbox, title, and the metadata that fits.
struct TaskRow: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    let task: TaskItem
    var onEdit: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Button(action: toggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? Color.accentColor : .secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Mark as not done" : "Mark as done")

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .strikethrough(task.isCompleted, color: .secondary)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                if !metadata.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(metadata, id: \.self) { item in
                            Text(item)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(task.isOverdue ? Color.red : .secondary)
                }
            }

            Spacer(minLength: 0)

            if task.priority != .none {
                Image(systemName: task.priority.symbolName)
                    .font(.caption)
                    .foregroundStyle(task.priority.tint)
            }

            if let list = task.list {
                Circle()
                    .fill(Color(hex: list.colorHex))
                    .frame(width: 8, height: 8)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onEdit?() }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                delete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button {
                task.isFlagged.toggle()
                save()
            } label: {
                Label("Flag", systemImage: task.isFlagged ? "flag.slash" : "flag")
            }
            .tint(.orange)
        }
    }

    private var metadata: [String] {
        var parts: [String] = []
        if let due = task.dueDate {
            parts.append(due.isToday ? due.shortTime : "\(due.agendaDayLabel) \(due.shortTime)")
        }
        if task.reminderDate != nil { parts.append("🔔") }
        if task.recurrence != .never { parts.append("↻") }
        if let list = task.list { parts.append(list.name) }
        return parts
    }

    // MARK: - Actions

    private func toggle() {
        withAnimation {
            if task.isCompleted {
                task.reopen()
            } else if task.complete() {
                NotificationScheduler.cancel(for: task.id)
            }
        }
        if !task.isCompleted {
            NotificationScheduler.reschedule(for: task)
        }
        save()
    }

    private func delete() {
        NotificationScheduler.cancel(for: task.id)
        context.delete(task)
        save()
    }

    private func save() {
        try? context.save()
        // Push the change out to the Lock Screen immediately.
        coordinator.refreshSnapshot(context: context)
    }
}

/// A calendar event line — visually distinct from tasks (no checkbox, a
/// coloured time rail) so the two never get confused at a glance.
struct EventRow: View {
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: event.calendarColorHex))
                .frame(width: 3)
                .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .fontWeight(event.isInProgress ? .semibold : .regular)

                HStack(spacing: 6) {
                    Text(timeLabel)
                    if let location = event.location, !location.isEmpty {
                        Text("· \(location)").lineLimit(1)
                    }
                    Image(systemName: event.source.symbolName)
                        .foregroundStyle(event.source.tint)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            if event.isInProgress {
                Text("Now")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.18), in: Capsule())
            }
        }
        .padding(.vertical, 2)
    }

    private var timeLabel: String {
        if event.isAllDay { return "All day" }
        return "\(event.startDate.shortTime) – \(event.endDate.shortTime)"
    }
}
