import Foundation

/// The App Group is the only thing the app and the widget extension have in
/// common: two separate processes, one shared container directory. Every path
/// the widget needs to read is derived from here.
enum AppGroup {
    /// Must match `APP_GROUP_ID` in `Config/Shared.xcconfig` and the App Groups
    /// capability on both targets.
    static let identifier = "group.com.davidoh.glance"

    /// Traps on a misconfigured App Group. That is intentional — a silent
    /// fallback to the app's private container produces a widget that is
    /// permanently, inexplicably empty, which is far harder to diagnose than a
    /// crash on first launch.
    static var containerURL: URL {
        guard let url = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: identifier
        ) else {
            fatalError(
                """
                App Group "\(identifier)" is not available to this target.
                Enable the App Groups capability on both the Glance app and the \
                GlanceWidget extension, and make sure the group identifier matches \
                APP_GROUP_ID in Config/Shared.xcconfig.
                """
            )
        }
        return url
    }

    /// SwiftData store, shared by the app and the widget's App Intents.
    static var storeURL: URL {
        containerURL.appending(path: "Glance.store")
    }

    /// Denormalised snapshot the widget timeline reads. See `WidgetSnapshot`.
    static var snapshotURL: URL {
        containerURL.appending(path: "widget-snapshot.json")
    }

    /// `UserDefaults` visible to both processes.
    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}
