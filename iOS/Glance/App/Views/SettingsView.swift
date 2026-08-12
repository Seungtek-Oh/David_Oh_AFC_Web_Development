import SwiftData
import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @State private var connectError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(CalendarSource.allCases) { source in
                        AccountRow(source: source, error: $connectError)
                    }
                } header: {
                    Text("Calendars")
                } footer: {
                    Text(
                        """
                        Apple Calendar covers any account already added in \
                        Settings → Apps → Calendar, including Google and Outlook. \
                        Connect an account directly only if you would rather not \
                        add it to iOS.
                        """
                    )
                }

                if coordinator.apple.isConnected {
                    Section("Visible Apple Calendars") {
                        CalendarToggleList()
                    }
                }

                Section("Sync") {
                    LabeledContent("Last sync") {
                        if let date = coordinator.lastSyncDate {
                            Text(date.compactRelative)
                        } else {
                            Text("Never")
                        }
                    }

                    Button {
                        Task { await coordinator.sync(context: context) }
                    } label: {
                        if coordinator.isSyncing {
                            HStack { ProgressView(); Text("Syncing…") }
                        } else {
                            Text("Sync now")
                        }
                    }
                    .disabled(coordinator.isSyncing)

                    if let error = coordinator.lastError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Link(destination: URL(string: UIApplication.openSettingsURLString)!) {
                        Label("Notification settings", systemImage: "bell.badge")
                    }
                } footer: {
                    Text(
                        """
                        To add the Lock Screen widget: long-press the Lock Screen, \
                        tap Customise, choose the widget row under the clock, then \
                        pick Glance.
                        """
                    )
                }

                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .navigationTitle("Settings")
            .alert(
                "Could not connect",
                isPresented: Binding(
                    get: { connectError != nil },
                    set: { if !$0 { connectError = nil } }
                )
            ) {
                Button("OK", role: .cancel) { connectError = nil }
            } message: {
                Text(connectError ?? "")
            }
        }
    }

    private var appVersion: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(short) (\(build))"
    }
}

/// One connect/disconnect row per calendar service.
private struct AccountRow: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    let source: CalendarSource
    @Binding var error: String?

    @State private var isWorking = false

    var body: some View {
        HStack {
            Image(systemName: source.symbolName)
                .foregroundStyle(source.tint)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(source.displayName)
                if !provider.isConfigured {
                    Text("Add a client ID in Config/Secrets.xcconfig")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if provider.isConnected {
                    Text("Connected")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            Spacer()

            if isWorking {
                ProgressView()
            } else if provider.isConnected {
                // Enabled/disabled without disconnecting, so you can mute a
                // noisy work calendar for the weekend and keep the tokens.
                Toggle("", isOn: enabledBinding)
                    .labelsHidden()
                Button("Sign out", action: disconnect)
                    .buttonStyle(.borderless)
                    .font(.caption)
            } else {
                Button("Connect", action: connect)
                    .buttonStyle(.bordered)
                    .disabled(!provider.isConfigured)
            }
        }
    }

    private var provider: any CalendarProvider {
        if let match = coordinator.providers.first(where: { $0.source == source }) {
            return match
        }
        return coordinator.apple
    }

    private var enabledBinding: Binding<Bool> {
        Binding(
            get: { coordinator.isEnabled(source) },
            set: { newValue in
                coordinator.setEnabled(newValue, for: source)
                Task { await coordinator.sync(context: context) }
            }
        )
    }

    private func connect() {
        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                try await coordinator.connect(source, context: context)
            } catch is CancellationError {
                // User backed out; nothing to report.
            } catch {
                if case OAuthError.cancelled = error { return }
                self.error = error.localizedDescription
            }
        }
    }

    private func disconnect() {
        isWorking = true
        Task {
            await coordinator.disconnect(source, context: context)
            isWorking = false
        }
    }
}

/// Per-calendar visibility toggles for EventKit, so a shared team calendar can
/// be hidden from the Lock Screen without unsubscribing from it.
private struct CalendarToggleList: View {
    @Environment(\.modelContext) private var context
    @Environment(CalendarSyncCoordinator.self) private var coordinator

    @State private var refreshToken = UUID()

    var body: some View {
        ForEach(coordinator.apple.availableCalendars()) { calendar in
            Toggle(isOn: Binding(
                get: { calendar.isEnabled },
                set: { newValue in
                    coordinator.apple.setCalendar(calendar.id, enabled: newValue)
                    refreshToken = UUID()
                    Task { await coordinator.sync(context: context) }
                }
            )) {
                Label {
                    Text(calendar.title)
                } icon: {
                    Circle()
                        .fill(Color(hex: calendar.colorHex))
                        .frame(width: 10, height: 10)
                }
            }
        }
        .id(refreshToken)
    }
}
