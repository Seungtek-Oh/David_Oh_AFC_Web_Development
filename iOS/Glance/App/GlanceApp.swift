import SwiftData
import SwiftUI

@main
struct GlanceApp: App {
    @State private var coordinator = CalendarSyncCoordinator()
    @Environment(\.scenePhase) private var scenePhase

    private let container = SharedModelContainer.shared

    init() {
        // Has to happen before the app finishes launching.
        BackgroundRefreshService.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(coordinator)
                .task {
                    let context = container.mainContext
                    SharedModelContainer.seedIfEmpty(context)
                    await NotificationScheduler.requestAuthorization()
                    await coordinator.sync(context: context)
                    BackgroundRefreshService.schedule()
                }
        }
        .modelContainer(container)
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                // Coming back from the Lock Screen: the widget may have ticked
                // something off, so re-read and re-sync.
                Task { await coordinator.sync(context: container.mainContext) }
            case .background:
                coordinator.refreshSnapshot(context: container.mainContext)
                BackgroundRefreshService.schedule()
            default:
                break
            }
        }
    }
}
