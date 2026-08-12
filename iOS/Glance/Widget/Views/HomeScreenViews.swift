import AppIntents
import SwiftUI
import WidgetKit

/// Home Screen and StandBy widget. Unlike the Lock Screen families this one
/// gets full colour and — through `Button(intent:)` — real interactivity: you
/// can tick tasks off without opening the app.
struct HomeAgendaView: View {
    @Environment(\.widgetFamily) private var family
    let entry: GlanceEntry

    var body: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 6 : 8) {
            header

            if entries.isEmpty {
                Spacer()
                Label("All clear", systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                ForEach(entries.prefix(rowLimit)) { item in
                    row(for: item)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.vertical, 2)
    }

    // MARK: - Pieces

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(entry.date.formatted(.dateTime.weekday(.abbreviated).day()))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Spacer()

            let progress = AgendaBuilder.todayProgress(from: snapshot)
            if progress.total > 0 {
                Text("\(progress.completed)/\(progress.total)")
                    .font(.caption2.weight(.medium))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func row(for item: AgendaEntry) -> some View {
        switch item {
        case .task(let task):
            HStack(spacing: 8) {
                // The interactive bit. WidgetKit runs the intent in the
                // extension and reloads the timeline; the app never launches.
                Button(intent: CompleteTaskIntent(taskID: task.id)) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 15))
                        .foregroundStyle(task.isCompleted ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain)

                Text(task.title)
                    .font(.system(size: 13))
                    .strikethrough(task.isCompleted, color: .secondary)
                    .lineLimit(1)

                Spacer(minLength: 2)

                if let due = task.dueDate {
                    Text(task.isOverdue ? "late" : due.shortTime)
                        .font(.system(size: 11, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(task.isOverdue ? .red : .secondary)
                }
            }

        case .event(let event):
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color(hex: event.calendarColorHex))
                    .frame(width: 3, height: 16)

                Text(event.title)
                    .font(.system(size: 13, weight: event.isInProgress ? .semibold : .regular))
                    .lineLimit(1)

                Spacer(minLength: 2)

                Text(event.isAllDay ? "all day" : event.startDate.shortTime)
                    .font(.system(size: 11, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Data

    private var snapshot: WidgetSnapshot {
        entry.configuration.filtered(entry.snapshot)
    }

    private var entries: [AgendaEntry] {
        AgendaBuilder.upcoming(
            from: snapshot,
            after: entry.date,
            limit: rowLimit,
            includeOverdue: entry.configuration.includeOverdue
        )
    }

    private var rowLimit: Int {
        switch family {
        case .systemSmall: 3
        case .systemMedium: 4
        case .systemLarge: 9
        default: 4
        }
    }
}
