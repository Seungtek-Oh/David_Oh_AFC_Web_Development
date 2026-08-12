import Foundation
import SwiftData

/// A named, coloured bucket of tasks — "Work", "Groceries", "AFC coursework".
@Model
final class TaskList {
    @Attribute(.unique) var id: UUID
    var name: String
    var colorHex: String
    var symbolName: String
    var sortIndex: Int

    @Relationship(deleteRule: .cascade, inverse: \TaskItem.list)
    var tasks: [TaskItem]

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = "5A6FD9",
        symbolName: String = "list.bullet",
        sortIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.symbolName = symbolName
        self.sortIndex = sortIndex
        self.tasks = []
    }

    var openTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }
    }

    /// Lists created the first time the app launches, so the widget has
    /// something to show before the user types anything.
    static var starterLists: [TaskList] {
        [
            TaskList(name: "Personal", colorHex: "5A6FD9", symbolName: "house.fill", sortIndex: 0),
            TaskList(name: "Work", colorHex: "E08A3C", symbolName: "briefcase.fill", sortIndex: 1),
            TaskList(name: "School", colorHex: "3FA796", symbolName: "graduationcap.fill", sortIndex: 2)
        ]
    }
}
