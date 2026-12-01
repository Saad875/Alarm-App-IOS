<p align="center">
  <img src="docs/icon.png" alt="Alarm App icon" width="128">
</p>

<h1 align="center">Alarm App</h1>

<p align="center">
  A clean, simple clock app for iPhone, built with SwiftUI.<br>
  Alarms, timer, stopwatch and reminders, all in one place.
</p>

<p align="center">
  <a href="https://github.com/Saad875/Alarm-App-IOS/actions/workflows/build.yml"><img src="https://github.com/Saad875/Alarm-App-IOS/actions/workflows/build.yml/badge.svg" alt="Build & Test"></a>
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift 5">
  <img src="https://img.shields.io/badge/iOS-17%2B-000000?logo=apple&logoColor=white" alt="iOS 17+">
  <img src="https://img.shields.io/badge/SwiftUI-MVVM-0A84FF" alt="SwiftUI MVVM">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

<p align="center">
  <img src="docs/screenshots/alarms-light.png" alt="Alarms" width="19%">
  <img src="docs/screenshots/timer-light.png" alt="Timer" width="19%">
  <img src="docs/screenshots/stopwatch-light.png" alt="Stopwatch" width="19%">
  <img src="docs/screenshots/reminders-light.png" alt="Reminders" width="19%">
  <img src="docs/screenshots/settings-light.png" alt="Settings" width="19%">
</p>

## Features

| | |
|---|---|
| ⏰ **Alarms** | Create, edit and delete alarms with a label, repeat days, sound and snooze. One-time alarms switch themselves off after ringing. |
| ⏳ **Timer** | Countdown timer with quick presets and a notification when it finishes, even if the app is closed. |
| ⏱️ **Stopwatch** | Start, stop, reset and record laps, with the fastest and slowest laps highlighted. |
| ✅ **Reminders** | One-off reminders with notes, delivered as local notifications. Overdue items stand out. |
| ⚙️ **Settings** | Snooze length, default sound, 24-hour time and in-app alert banners. |
| 🌙 **Dark mode** | Full light and dark support, with matching light, dark and tinted app icons. |

## Dark mode

<p align="center">
  <img src="docs/screenshots/alarms-dark.png" alt="Alarms in dark mode" width="19%">
  <img src="docs/screenshots/timer-dark.png" alt="Timer in dark mode" width="19%">
  <img src="docs/screenshots/stopwatch-dark.png" alt="Stopwatch in dark mode" width="19%">
  <img src="docs/screenshots/reminders-dark.png" alt="Reminders in dark mode" width="19%">
  <img src="docs/screenshots/settings-dark.png" alt="Settings in dark mode" width="19%">
</p>

## Requirements

- Xcode 16 or later
- iOS 17.0 or later (iPhone and iPad)

## Getting started

```bash
git clone https://github.com/Saad875/Alarm-App-IOS.git
cd Alarm-App-IOS
open AlarmApp.xcodeproj
```

1. Pick an iPhone simulator (or your device) and press **⌘R**.
2. Allow notifications when asked, so alarms and timers can ring.

To run on a real iPhone, select your team under **Signing & Capabilities** and change the bundle identifier (`com.example.AlarmApp`) to your own.

## Running the tests

Press **⌘U** in Xcode, or from the command line:

```bash
xcodebuild test -project AlarmApp.xcodeproj -scheme AlarmApp \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

The tests cover the use cases, models, time formatting and on-disk storage. Every push runs them on GitHub Actions.

## Architecture

The app follows Clean Architecture with MVVM, so business rules don't depend on SwiftUI or iOS frameworks:

```
┌───────────────────────────────┐
│ Presentation  (SwiftUI + MVVM) │  Views and @Observable view models
└──────────────┬────────────────┘
               ▼
┌───────────────────────────────┐
│ Domain                         │  Entities, use cases, repository
│                                │  and service protocols
└──────────────▲────────────────┘
               │ implements
┌──────────────┴────────────────┐
│ Data                           │  JSON file storage, UserDefaults,
│                                │  UserNotifications, system sounds
└───────────────────────────────┘
```

```
AlarmApp/
├── App/            Entry point, tab bar, dependency container, demo mode
├── Domain/         Entities, repository/service protocols and use cases
├── Data/           Persistence, repositories and notification/sound services
├── Presentation/   SwiftUI screens and view models (one folder per tab)
└── Resources/      Asset catalog (app icon, launch screen, colors)
AlarmAppTests/      Unit tests and test doubles
Config/Info.plist   Launch screen configuration
```

Dependencies are wired together in `App/AppContainer.swift`.

## Demo mode and screenshots

Debug builds support a demo mode with sample alarms and reminders, so screenshots never show your personal data:

```bash
xcrun simctl launch booted com.example.AlarmApp -demoMode YES -demoTab 0
```

`-demoTab` opens a tab from 0 (Alarms) to 4 (Settings). The **Screenshots** workflow in GitHub Actions uses this to capture every tab in light and dark mode.

## Custom alarm sounds

Add `.caf` files named after the sounds in `AlarmSound.swift` (for example `radar.caf`, 30 seconds max) to the app target. If a file is missing, the default iOS notification sound is used.

## Limitations

iOS only lets third-party apps ring alarms through local notifications, so an alarm plays its sound for up to 30 seconds and follows the device's Focus and silent settings.

## Roadmap

- [ ] Bundle custom alarm sounds
- [ ] Home Screen and Lock Screen widgets
- [ ] Live Activity for the running timer
- [ ] Localization

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [changelog](CHANGELOG.md).

## License

Released under the [MIT License](LICENSE). © 2026 Muhammad Saad
