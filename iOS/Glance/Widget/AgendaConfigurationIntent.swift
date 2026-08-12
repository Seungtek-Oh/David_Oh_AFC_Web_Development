import AppIntents
import WidgetKit

/// What the widget shows. Editable by long-pressing the widget and choosing
/// "Edit Widget", so the same widget can be a task list on one Lock Screen page
/// and a meeting ticker on another.
struct AgendaConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Agenda Options"
    static var description = IntentDescription("Choose what appears in your Glance widget.")

    @Parameter(title: "Show", default: .everything)
    var contentFilter: AgendaContentFilter

    @Parameter(title: "Include overdue tasks", default: true)
    var includeOverdue: Bool

    @Parameter(title: "Hide completed", default: true)
    var hideCompleted: Bool

    init() {}

    init(contentFilter: AgendaContentFilter, includeOverdue: Bool = true, hideCompleted: Bool = true) {
        self.contentFilter = contentFilter
        self.includeOverdue = includeOverdue
        self.hideCompleted = hideCompleted
    }

    /// Applies the configuration to a raw snapshot.
    func filtered(_ snapshot: WidgetSnapshot) -> WidgetSnapshot {
        var result = snapshot

        switch contentFilter {
        case .everything:
            break
        case .tasksOnly:
            result.events = []
        case .eventsOnly:
            result.tasks = []
        }

        if hideCompleted {
            result.tasks = result.tasks.filter { !$0.isCompleted }
        }
        if !includeOverdue {
            result.tasks = result.tasks.filter { !$0.isOverdue }
        }

        return result
    }
}

enum AgendaContentFilter: String, AppEnum {
    case everything
    case tasksOnly
    case eventsOnly

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Content")

    static var caseDisplayRepresentations: [AgendaContentFilter: DisplayRepresentation] = [
        .everything: "Tasks & Events",
        .tasksOnly: "Tasks Only",
        .eventsOnly: "Events Only"
    ]
}
