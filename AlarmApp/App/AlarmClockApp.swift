import SwiftUI

@main
@MainActor
struct AlarmClockApp: App {
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootTabView(container: container)
        }
    }
}
