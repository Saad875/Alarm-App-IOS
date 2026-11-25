# Alarm App (SwiftUI)

> 🚧 **Work in progress.** This app is not finished yet. The code is shared to show the current progress, so expect missing features and rough edges.

<p align="center"><img src="docs/screenshot.png" alt="Alarm App screenshot" width="320"></p>

A basic iOS clock app with **Alarms, Timer, Stopwatch, Reminders and Settings**, written in Swift + SwiftUI with a clean architecture.

## How to run

1. You need a Mac with **Xcode 16 or newer** (iOS 17+ target).
2. Clone this repo, then double-click **`AlarmApp.xcodeproj`**.
3. Pick an iPhone simulator at the top of Xcode and press **Run (⌘R)**.
4. When the app asks, tap **Allow** for notifications (alarms need it).

To run on your own iPhone: select the **AlarmApp** target → *Signing & Capabilities* → choose your **Team**, and change the Bundle Identifier (e.g. `com.yourname.AlarmApp`) if Xcode says it's taken.

## Features

| Tab | What it does |
|---|---|
| **Alarms** | Add / edit / delete alarms. Time, repeat days (with Weekdays / Weekends / Daily shortcuts), label, sound, snooze, on/off switch. One-time alarms switch off after they ring. |
| **Timer** | Hours/min/sec wheels, quick presets, progress ring, pause/resume/cancel, rings even if the app is closed. |
| **Stopwatch** | Start / stop / lap / reset, lap list with fastest (green) and slowest (red) laps. |
| **Reminders** | Title, notes, date & time, "Notify me", mark done, swipe to delete, hide completed. |
| **Settings** | Snooze length, default sound, 24-hour time, show alerts while app is open, notification permission status. |

Alarm notifications have **Snooze** and **Stop** buttons (long-press / pull down the notification).

## Folder structure (clean architecture)

```
AlarmApp/
├── App/                      App entry point, dependency container, tab bar
├── Domain/                   Pure Swift — no UI, no iOS frameworks
│   ├── Entities/             Alarm, Reminder, AppSettings, Weekday, AlarmSound, Lap
│   ├── Repositories/         Protocols: AlarmRepository, ReminderRepository, SettingsRepository
│   ├── Services/             Protocols: NotificationScheduler, SoundPlayer
│   └── UseCases/             SaveAlarm, DeleteAlarm, ToggleAlarm, SaveReminder, UpdateSettings, ...
├── Data/                     Implementations of the Domain protocols
│   ├── Persistence/          JSONFileStore (saves JSON files in Documents)
│   ├── Repositories/         LocalAlarmRepository, LocalReminderRepository, UserDefaultsSettingsRepository
│   └── Services/             LocalNotificationService (UserNotifications), SystemSoundPlayer
├── Presentation/             MVVM: SwiftUI View + @Observable ViewModel per screen
│   ├── Common/               Formatters, button style, error alert
│   ├── Alarms/  Timer/  Stopwatch/  Reminders/  Settings/
└── Resources/                Assets (app icon, accent color)
```

**Flow:** `View → ViewModel → UseCase → Repository / Service protocol ← Data implementation`.
Dependencies point inward: Presentation and Data both depend on Domain, Domain depends on nothing. Everything is wired in `App/AppContainer.swift`, so swapping storage (e.g. to SwiftData or Core Data) only means writing a new repository class.

The Xcode project uses Xcode 16 "synchronized folders", so any new `.swift` file you put inside `AlarmApp/` is picked up automatically.

## Custom alarm sounds (optional)

By default alarms use the standard iOS notification sound. To use your own, add files named
`radar.caf`, `beacon.caf`, `chimes.caf`, `classic.caf` or `digital.caf` (30 seconds max) anywhere inside the `AlarmApp/` folder. In-app previews use built-in system sounds.

## Good to know

- Alarms are local notifications, so they ring with the **ringer switch on**. Silent mode / Focus can mute them. (Apple only lets the built-in Clock app, or apps using the newer iOS 26 *AlarmKit*, ring through silent mode.)
- iOS allows max **64** pending notifications per app. Each repeat day of an alarm uses one.
- Data is saved on the device (`alarms.json`, `reminders.json` in Documents, settings in UserDefaults).
