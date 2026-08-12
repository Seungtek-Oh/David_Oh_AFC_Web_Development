import Foundation
import SwiftData

/// The one `ModelContainer` both processes open, backed by the App Group so a
/// tap on the widget's checkbox writes to the same database the app reads.
enum SharedModelContainer {
    static let schema = Schema([TaskItem.self, TaskList.self])

    /// Shared instance. Built lazily and only once per process.
    static let shared: ModelContainer = {
        let configuration = ModelConfiguration(
            schema: schema,
            url: AppGroup.storeURL,
            cloudKitDatabase: .none
        )
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Could not open the Glance store at \(AppGroup.storeURL): \(error)")
        }
    }()

    /// In-memory container for previews and unit tests.
    static func inMemory() throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: configuration)
    }

    /// Seeds the starter lists and a couple of example tasks the first time the
    /// app runs, so the widget gallery preview is not blank.
    @MainActor
    static func seedIfEmpty(_ context: ModelContext) {
        let descriptor = FetchDescriptor<TaskList>()
        let existing = (try? context.fetchCount(descriptor)) ?? 0
        guard existing == 0 else { return }

        let lists = TaskList.starterLists
        for list in lists {
            context.insert(list)
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let samples: [(String, Int, Priority, TaskList?)] = [
            ("Review lecture notes", 9, .medium, lists.last),
            ("Stand-up with the team", 10, .high, lists.dropFirst().first),
            ("Pick up groceries", 18, .low, lists.first)
        ]

        for (offset, sample) in samples.enumerated() {
            let (title, hour, priority, list) = sample
            let due = calendar.date(byAdding: .hour, value: hour, to: today)
            let task = TaskItem(
                title: title,
                dueDate: due,
                reminderDate: due,
                priority: priority,
                list: list,
                sortIndex: offset
            )
            context.insert(task)
        }

        try? context.save()
    }
}
