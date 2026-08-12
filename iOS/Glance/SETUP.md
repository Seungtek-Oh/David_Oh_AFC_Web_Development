# Setting up Glance

Follow these in order. Steps 1–3 get you a running app with Apple Calendar
sync (which already covers Google and Outlook accounts added to iOS). Steps
4–5 are only needed for direct Google / Outlook sign-in.

---

## 1. Generate the Xcode project

```bash
brew install xcodegen        # once
cd iOS/Glance
make open
```

`make open` runs `xcodegen generate` and opens `Glance.xcodeproj`. The project
file is generated, not committed — edit `project.yml` and re-run rather than
changing project settings in the Xcode UI, or your changes will be lost on the
next generate.

<details>
<summary>Building the project by hand instead (no XcodeGen)</summary>

1. Xcode → **File → New → Project → iOS → App**, named `Glance`, interface
   SwiftUI, storage None, bundle ID `com.davidoh.glance`.
2. **File → New → Target → Widget Extension**, named `GlanceWidget`. Uncheck
   *Include Live Activity*, **check** *Include Configuration App Intent*.
3. Delete the placeholder source files both templates created.
4. Drag `App/`, `Shared/`, `Widget/` and `Config/` into the project with
   *Create groups* selected.
5. Set target membership carefully — this is the part that goes wrong:
   - `Shared/**` → **both** `Glance` and `GlanceWidget`
   - `App/**` → `Glance` only
   - `Widget/**` → `GlanceWidget` only
6. Set each target's Info.plist and entitlements file in *Build Settings* to
   the matching files under `Config/` and `*/Resources/`.
7. Add `Config/Shared.xcconfig` under the project's *Configurations* for both
   Debug and Release.
</details>

## 2. Signing and the App Group

The App Group is what lets the widget see your tasks. Get it wrong and the
widget is permanently empty — the app deliberately crashes on launch with an
explanatory message rather than failing silently.

For **each** of the two targets (`Glance` and `GlanceWidget`), under
*Signing & Capabilities*:

1. Pick your **Team**. Xcode will register the bundle IDs
   (`com.davidoh.glance` and `com.davidoh.glance.widget`).
2. Add the **App Groups** capability and check
   `group.com.davidoh.glance`, creating it on the first target.
3. On the app target only, add **Keychain Sharing** — the OAuth refresh tokens
   live there.

If you use a different bundle ID prefix (you will, if `com.davidoh` is taken),
change all four of these together:

| Where | Value |
|---|---|
| `Config/Shared.xcconfig` | `APP_BUNDLE_ID`, `APP_GROUP_ID`, `KEYCHAIN_ACCESS_GROUP_SUFFIX` |
| `Shared/Store/AppGroup.swift` | `AppGroup.identifier` |
| `App/Resources/Info.plist` | `BGTaskSchedulerPermittedIdentifiers` |
| `App/Services/BackgroundRefreshService.swift` | `taskIdentifier` |

## 3. Run it

Build and run on a **physical iPhone**. The Simulator can show Home Screen
widgets but not Lock Screen ones, so a real device is the only way to see the
feature you actually want.

On first launch the app asks for notification permission, then Settings →
**Apple Calendar → Connect** asks for calendar access.

### Add the Lock Screen widget

1. Long-press the Lock Screen → **Customise** → tap the **Lock Screen** card.
2. Tap the widget area **under the clock** (rectangular) or the row **above**
   it (inline).
3. Scroll to **Glance** and pick a widget:
   - *Agenda* — three rows of tasks and events (rectangular)
   - *Next Event* — countdown to your next meeting (circular)
   - *Today's Progress* — completion ring (circular)
4. Long-press the placed widget → **Edit Widget** to switch between tasks,
   events or both.

### Add the Home Screen widget

Long-press the Home Screen → **+** → search **Glance**. The Home Screen
versions have working checkboxes; tapping one completes the task in place
without opening the app.

---

## 4. Google Calendar (optional)

Only needed if you want to sign in to a Google account *directly* rather than
adding it to iOS under Settings → Apps → Calendar.

1. <https://console.cloud.google.com> → create or select a project.
2. **APIs & Services → Library** → enable **Google Calendar API**.
3. **APIs & Services → OAuth consent screen** → External → fill in the app
   name and your email. Add the scope
   `https://www.googleapis.com/auth/calendar.readonly`. While the app is in
   *Testing*, add your own Google account under **Test users** — sign-in fails
   for anyone not on that list.
4. **Credentials → Create Credentials → OAuth client ID → iOS**, bundle ID
   `com.davidoh.glance`.
5. `make secrets`, then put the client ID and its reversed form into
   `Config/Secrets.xcconfig`:

   ```
   GOOGLE_CLIENT_ID = 1234-abcd.apps.googleusercontent.com
   GOOGLE_REVERSED_CLIENT_ID = com.googleusercontent.apps.1234-abcd
   ```

   The reversed ID is registered as a URL scheme in `Info.plist`; that is the
   callback `ASWebAuthenticationSession` waits for.
6. Re-run `make project` so the new value reaches the build, then rebuild.

## 5. Outlook / Microsoft 365 (optional)

1. <https://entra.microsoft.com> → **App registrations → New registration**.
2. Supported account types: *Accounts in any organizational directory and
   personal Microsoft accounts*.
3. **Authentication → Add a platform → Mobile and desktop applications →
   Custom redirect URI**: `glance://auth/microsoft`.
4. **API permissions → Add → Microsoft Graph → Delegated**: `Calendars.Read`
   and `User.Read`. On a work tenant an admin may need to grant consent.
5. Copy the **Application (client) ID** into `Config/Secrets.xcconfig` as
   `MICROSOFT_CLIENT_ID`. Leave `MICROSOFT_TENANT = common` unless you are
   locking the app to one organisation.
6. `make project` and rebuild.

---

## Troubleshooting

**The widget is blank / says "All clear" when it shouldn't.**
The snapshot file is missing or the App Group is misconfigured. Open the app
once (it writes the snapshot on launch and on backgrounding), then check that
both targets list the same group under *Signing & Capabilities*.

**The widget shows stale data.**
Widget timelines are refreshed at the system's discretion, and iOS budgets how
often. The app forces `WidgetCenter.shared.reloadAllTimelines()` after every
edit, so a stale widget usually means the *data* is stale, not the widget —
check Settings → *Last sync*.

**Calendar events never appear.**
Settings → *Last sync* shows the error from any provider that failed. For
Apple Calendar, also confirm the individual calendars are toggled on under
*Visible Apple Calendars*.

**`fatalError: App Group ... is not available to this target`.**
Exactly what it says: the group is missing from one of the two targets'
entitlements, or the identifier does not match `AppGroup.identifier`.

**Google sign-in returns `redirect_uri_mismatch`.**
`GOOGLE_REVERSED_CLIENT_ID` does not match the client ID, or the OAuth client
was created as *Web application* rather than *iOS*.

**Background refresh never runs.**
`BGAppRefreshTask` scheduling is a hint; iOS decides based on how you use the
app, and it never fires in the Simulator. To force one, run on device, pause
the debugger and enter:

```
e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.davidoh.glance.refresh"]
```
