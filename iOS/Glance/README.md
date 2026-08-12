# Glance

A SwiftUI to-do planner whose tasks, reminders and synced calendars — Apple,
Google and Outlook — appear directly on the iPhone Lock Screen.

## What it does

- **Tasks and lists** — due dates, reminders, priorities, flags, repeating
  tasks (daily / weekdays / weekly / monthly), colour-coded lists.
- **Local reminders** — scheduled notifications, with high-priority tasks
  marked time-sensitive so they break through Focus modes.
- **Calendar sync** — three providers behind one interface:
  - **Apple Calendar** via EventKit. This is the one to start with: any Google,
    Outlook or Exchange account already added under *Settings → Apps → Calendar*
    is read automatically, with no OAuth setup at all.
  - **Google Calendar** via the Calendar v3 REST API.
  - **Outlook / Microsoft 365** via Microsoft Graph `/me/calendarView`.
- **A merged agenda** — tasks and events interleaved in one sorted timeline,
  the same code path in the app and in the widgets.
- **Widgets**, which is the point of the app:
  - **Lock Screen** — `accessoryInline` (one line above the clock),
    `accessoryCircular` (progress ring or a countdown to the next meeting) and
    `accessoryRectangular` (three-row agenda under the clock).
  - **Home Screen / StandBy** — small, medium and large, with tappable
    checkboxes that complete a task without opening the app.
  - **Configurable** — long-press → *Edit Widget* to switch between tasks,
    events, or both.

## Requirements

- macOS with **Xcode 15** or later
- **iOS 17** deployment target (SwiftData, interactive widgets and
  `AppIntentConfiguration` all require it)
- A paid or free Apple Developer account for on-device testing. **Lock Screen
  widgets do not appear in the Simulator's Lock Screen** — you need a real
  iPhone to see the finished thing.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
  to generate the `.xcodeproj`

## Getting started

```bash
cd iOS/Glance
make secrets     # optional — only needed for direct Google/Outlook sign-in
make open        # generates Glance.xcodeproj and opens it
```

Then in Xcode: select your team under *Signing & Capabilities* for **both** the
`Glance` and `GlanceWidget` targets, and run.

Full instructions — including the App Group, the OAuth app registrations, and
how to add the widget to your Lock Screen — are in [SETUP.md](SETUP.md).

## How the widget sees your data

Two processes, one App Group.

```
┌─────────────────────┐                    ┌──────────────────────┐
│   Glance (app)      │                    │  GlanceWidget (ext)  │
│                     │                    │                      │
│  SwiftData ◄────────┼── group container ─┼──────► App Intents   │
│      │              │   Glance.store     │        (tick a task) │
│      ▼              │                    │                      │
│  SnapshotStore ─────┼── widget-snapshot ─┼──────► Timeline      │
│                     │        .json       │        provider      │
│  CalendarSync ──────┘                    └──────────────────────┘
│   Apple / Google / Microsoft
└─────────────────────┘
```

The widget **reads** a plain JSON snapshot rather than querying SwiftData: a
timeline refresh runs on a tight time and memory budget, and a schema change
should never be able to break somebody's Lock Screen. The widget **writes**
through SwiftData, because `CompleteTaskIntent` runs in the extension's process
and needs to hit the real database — which is why the store lives in the App
Group too. After any write, the snapshot is regenerated and the timeline
reloaded.

`AgendaBuilder` is pure functions over value types, so the identical merge and
sort logic runs in the app, in the extension, and in tests.

## Layout

```
Config/       xcconfig build settings and entitlements
Shared/       Compiled into BOTH targets
  Models/     TaskItem, TaskList, CalendarEvent, Priority, Recurrence
  Store/      App Group paths, SwiftData container, widget snapshot
  Agenda/     The task + event merge logic
  Intents/    App Intents the widget buttons invoke
  Util/       Formatting, notification scheduling
App/          The iPhone app
  Views/      Today, Upcoming, Lists, Editor, Settings
  Services/   Calendar sync, background refresh, OAuth, providers
Widget/       The widget extension
  Views/      Lock Screen and Home Screen layouts
```

## Notes on the approach

**No third-party dependencies.** Google's and Microsoft's SDKs are large, and
what they do here is two HTTPS calls and a system web view. `OAuthClient` is a
~200-line authorization-code + PKCE implementation that both providers accept,
which keeps the project buildable from a clean checkout with no package
resolution step.

**Which calendar path to use.** EventKit is genuinely the better default —
it is free of OAuth, it inherits whatever the user already configured, and it
keeps working when a refresh token expires. The direct Google and Microsoft
providers are there for accounts the user would rather not add to iOS system
settings. When both paths return the same meeting, `CalendarSyncCoordinator`
de-duplicates on title + start + end and keeps the direct provider's copy.
