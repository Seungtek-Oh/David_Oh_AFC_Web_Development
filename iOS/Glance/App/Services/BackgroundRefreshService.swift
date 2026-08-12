import BackgroundTasks
import Foundation
import SwiftData

/// Keeps the Lock Screen honest while the app is closed.
///
/// WidgetKit will happily re-render on its own schedule, but it can only draw
/// what is already in the snapshot — so something has to go and fetch new
/// calendar events. `BGAppRefreshTask` is that something. iOS decides when it
/// actually runs based on usage patterns, so this is best-effort: the widget's
/// own timeline still refreshes on its own regardless.
enum BackgroundRefreshService {
    static let taskIdentifier = "com.davidoh.glance.refresh"

    /// Call once from the app's initialiser. Registering after launch finishes
    /// throws, so this cannot be deferred.
    static func register() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: taskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            handle(refreshTask)
        }
    }

    static func schedule(after interval: TimeInterval = 30 * 60) {
        let request = BGAppRefreshTaskRequest(identifier: taskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: interval)
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            // The Simulator has no scheduler and the OS rejects duplicates —
            // both are expected and not worth surfacing to the user.
            print("[Glance] Could not schedule background refresh: \(error)")
        }
    }

    private static func handle(_ task: BGAppRefreshTask) {
        // Queue the next one first: if this run is killed we still get another
        // chance later.
        schedule()

        let work = Task { @MainActor in
            // A fresh coordinator rather than the UI's: it reads its tokens
            // from the Keychain and its settings from the shared defaults, so
            // it needs nothing from the (probably deallocated) view layer, and
            // nothing main-actor-isolated has to cross into the scheduler's
            // callback.
            let coordinator = CalendarSyncCoordinator()
            let context = ModelContext(SharedModelContainer.shared)
            await coordinator.sync(context: context)
            task.setTaskCompleted(success: !Task.isCancelled)
        }

        task.expirationHandler = {
            work.cancel()
        }
    }
}
