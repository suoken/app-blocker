# AppBlocker

A strict, native macOS menu-bar app that enforces daily time limits on apps you choose
(weekday vs. weekend limits, per-day-of-week active toggles). When a limit is hit, the
app is force-quit and a "Time's up" overlay appears. Re-launches the same day are killed
immediately.

Built in Swift + SwiftUI as a single executable (no Xcode project file — opens directly
from `Package.swift` in Xcode).

Not fully tested but it does work.

## Requirements

- macOS 13+ (you're on 26.4 — fine)
- Xcode 15+ installed at `/Applications/Xcode.app` (you have 26.2)
- Builds with the bundled Command Line Tools too — no Xcode license click-through needed
  for the basic dev loop

## Build & run

```bash
cd /Users/kensuong/dev/app-blocker
swift build -c release
.build/release/AppBlocker            # production: limits in minutes
APPBLOCKER_TESTMODE=1 .build/release/AppBlocker   # test mode: limits in seconds
```

Or one-shot dev:

```bash
swift run -c release
```

Look for the hourglass icon in your menu bar.

## First use

1. Click the hourglass → **Settings**.
2. Click **+** to add an app. The picker scans `/Applications`, `/System/Applications`,
   and `~/Applications`. For Steam games living elsewhere, use **Choose .app file…**.
3. Set weekday + weekend limits and active days. Done — it's enforcing now.

## How limits work

- `weekday` = Mon–Fri, `weekend` = Sat–Sun (system calendar).
- Each tracked app accumulates wall-clock seconds **while running** (foreground or
  background — minimized still counts).
- At limit: every running instance gets `terminate()` (graceful quit). After 2 seconds
  any survivors get `forceTerminate()` (SIGKILL). Helper processes sharing the bundle
  ID are killed too.
- Re-launches the same day are killed immediately (the rule is still over).
- Strict mode: there is no override. Edit `rules.json` to change limits.

## Data files

`~/Library/Application Support/AppBlocker/`
- `rules.json` — your blocking rules
- `usage.json` — per-day, per-bundle-id seconds used (last 30 days)

To wipe and start over: `rm -rf ~/Library/Application\ Support/AppBlocker`

## Verification

With `APPBLOCKER_TESTMODE=1`, "minutes" become seconds — a 10-minute limit fires after
10 seconds. Recommended test plan:

1. Add **Calculator** with a 10-minute limit; open it → ring fills → at 10s overlay
   appears, Calc quits, relaunch quits immediately. ✅
2. Add **TextEdit**, type something, leave dirty doc → confirm escalation from
   `terminate()` to `forceTerminate()` after the 2s grace.
3. Sleep your Mac with a tracked app open for 30s → wake → usage advanced by active
   seconds only, not 30+ s.
4. `sudo date 010100002000.00` (set system clock back) → usage **not** reset.
5. Reboot → rules + today's usage survive.
6. Disable test mode, point at Civ7 with 60-min weekday / 180-min weekend, play a real
   session.

## Limitations

- **Launch at login** in General settings only works once the binary is wrapped as a
  proper `.app` bundle (`SMAppService.mainApp` requires it). The toggle is wired but
  will silently fail when run from `.build/release/`. To get launch-at-login: open
  `Package.swift` in Xcode → File → New Target → macOS App, copy sources, and build.
  Or add it manually via System Settings → General → Login Items.
- **Sandbox must remain off.** A sandboxed process can't enumerate or terminate other
  apps. SwiftPM executables are non-sandboxed by default — don't change that.
- **System clock cheat:** `ContinuousClock` is used for tick deltas, so jumping the
  clock backward doesn't reset usage. But a determined user can always open Activity
  Monitor and force-quit AppBlocker itself. Strict mode is honor-system at the
  bottom — the friction is the point.

## Project layout

```
Sources/AppBlocker/
  AppBlockerApp.swift            # @main + AppDelegate (sets accessory policy)
  Models/
    Rule.swift                   # bundleID, weekday/weekend limits, per-day active
    UsageRecord.swift            # day-keyed seconds-per-bundle-ID
    InstalledApp.swift
  Services/
    Storage.swift                # JSON read/write helpers
    RulesStore.swift             # ObservableObject persisting rules.json
    UsageStore.swift             # persisting usage.json + day-rotate + clock-change
    InstalledAppsScanner.swift   # scans /Applications etc.
    AppMonitor.swift             # 1s tick + NSWorkspace observers
    Enforcer.swift               # check usage vs limit → overlay + terminate
    LimitOverlayController.swift # NSPanel host (.floating, joins all spaces)
    SleepWakeObserver.swift      # pause tick on sleep, resume on wake
    LaunchAtLogin.swift          # SMAppService wrapper
    TestMode.swift               # env-var debug flag
  Views/
    MenuBarContentView.swift
    SettingsView.swift           # NavigationSplitView: rules sidebar + editor
    RuleListView.swift
    RuleEditorView.swift         # weekday/weekend steppers + 7-day toggles
    AppPickerView.swift          # searchable picker + .app file fallback
    LimitReachedView.swift       # the "Time's up" overlay body
    ProgressRingView.swift
    Formatting.swift             # AppIconView, DurationFormat
```
