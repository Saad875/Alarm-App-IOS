# Contributing

Thanks for your interest in improving Alarm App!

## Getting set up

1. Fork and clone the repository.
2. Open `AlarmApp.xcodeproj` in Xcode 16 or later.
3. Run the app with `⌘R` and the tests with `⌘U`.

## Making changes

- Create a branch from `main` for your change.
- Keep the existing layers separate: business rules go in `Domain`, storage and system APIs in `Data`, and SwiftUI screens and view models in `Presentation`.
- Add or update unit tests in `AlarmAppTests` for new logic. The test doubles in `TestDoubles.swift` make use cases easy to test without notifications or disk access.
- Follow the formatting in `.editorconfig` (4 spaces, no trailing whitespace).

## Opening a pull request

- Describe what changed and why, and add screenshots for UI changes.
- Make sure the **Build & Test** check passes.

## Reporting bugs and ideas

Use the issue templates for bug reports and feature requests.
