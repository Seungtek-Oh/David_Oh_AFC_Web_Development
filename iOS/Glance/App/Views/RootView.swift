import SwiftData
import SwiftUI

struct RootView: View {
    @State private var selection: Tab = .today

    enum Tab: Hashable {
        case today, upcoming, lists, settings
    }

    var body: some View {
        TabView(selection: $selection) {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
                .tag(Tab.today)

            UpcomingView()
                .tabItem { Label("Upcoming", systemImage: "calendar") }
                .tag(Tab.upcoming)

            ListsView()
                .tabItem { Label("Lists", systemImage: "list.bullet") }
                .tag(Tab.lists)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(Tab.settings)
        }
        .onOpenURL { url in
            // `glance://task/<uuid>` — how a notification tap and the widget's
            // deep links get back into the app.
            guard url.scheme == "glance", url.host == "task" else { return }
            selection = .today
        }
    }
}

#Preview {
    RootView()
        .environment(CalendarSyncCoordinator())
        .modelContainer(try! SharedModelContainer.inMemory())
}
