<p align="center"><img src="docs/icon.png" alt="Alarm App icon" width="128"></p>

<h1 align="center">Alarm App</h1>

<p align="center">A clean, simple clock app for iPhone built with SwiftUI.</p>

<p align="center"><img src="docs/screenshot.png" alt="Alarm App screenshot" width="300"></p>

## Features

- **Alarms**: create, edit and delete alarms with a label, repeat days, sound and snooze
- **Timer**: countdown timer with a notification when it finishes
- **Stopwatch**: start, pause, reset and record laps
- **Reminders**: one-off reminders delivered as local notifications
- **Settings**: snooze length, default sound, 24-hour time and in-app alert banners
- Light and dark mode, with a matching app icon (light, dark and tinted) and launch screen

## Requirements

- Xcode 16 or later
- iOS 17.0 or later (iPhone and iPad)

## Getting started

1. Clone the repository:
   ```bash
   git clone https://github.com/saad875/alarm-app-ios.git
   ```
2. Open `AlarmApp.xcodeproj` in Xcode.
3. Pick an iPhone simulator (or your device) and press **Run**.
4. Allow notifications when asked, so alarms and timers can ring.

To run on a real iPhone, select your team under **Signing & Capabilities** and change the bundle identifier (`com.example.AlarmApp`) to your own.

## Project structure

The app follows a simple Clean Architecture + MVVM layout:

```
AlarmApp/
├── App/            Entry point, tab bar and dependency container
├── Domain/         Entities, repository/service protocols and use cases
├── Data/           JSON file storage, UserDefaults settings, notifications, sounds
├── Presentation/   SwiftUI screens and view models (one folder per tab)
└── Resources/      Asset catalog (app icon, launch screen, colors)
Config/Info.plist   Launch screen configuration
```

`project.yml` can regenerate the Xcode project with [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed.

## Custom alarm sounds

Add `.caf` files named after the sounds in `AlarmSound.swift` (for example `radar.caf`, 30 seconds max) to the app target. If a file is missing, the default iOS notification sound is used.

## Notes

iOS only lets third-party apps ring alarms through local notifications, so an alarm plays its sound for up to 30 seconds and respects the device's Focus and silent settings.

## License

Released under the [MIT License](LICENSE).
