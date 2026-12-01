import XCTest
@testable import AlarmApp

final class JSONFileStoreTests: XCTestCase {
    private var folder: URL!

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
    }

    func testLoadReturnsEmptyWhenFileIsMissing() throws {
        let store = JSONFileStore<Alarm>(fileName: "missing.json", directory: folder)
        XCTAssertEqual(try store.load(), [])
    }

    func testUpsertInsertsThenReplaces() throws {
        let store = JSONFileStore<Alarm>(fileName: "alarms.json", directory: folder)
        var alarm = Alarm(hour: 6, minute: 0)

        try store.upsert(alarm)
        alarm.label = "Gym"
        try store.upsert(alarm)

        XCTAssertEqual(try store.load(), [alarm])
    }

    func testRemoveDeletesOnlyMatchingItem() throws {
        let store = JSONFileStore<Alarm>(fileName: "alarms.json", directory: folder)
        let first = Alarm(hour: 6, minute: 0)
        let second = Alarm(hour: 7, minute: 0)
        try store.save([first, second])

        try store.remove(id: first.id)

        XCTAssertEqual(try store.load(), [second])
    }

    func testLocalAlarmRepositoryPersistsAcrossInstances() throws {
        let alarm = Alarm(hour: 9, minute: 30)
        try LocalAlarmRepository(store: JSONFileStore(fileName: "alarms.json", directory: folder)).save(alarm)

        let reloaded = try LocalAlarmRepository(store: JSONFileStore(fileName: "alarms.json", directory: folder)).fetchAll()

        XCTAssertEqual(reloaded, [alarm])
    }
}

final class UserDefaultsSettingsRepositoryTests: XCTestCase {
    private let suiteName = "AlarmAppTests.settings"

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testReturnsDefaultsWhenNothingSaved() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        XCTAssertEqual(UserDefaultsSettingsRepository(defaults: defaults).load(), .default)
    }

    func testSaveAndLoadRoundTrip() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let repository = UserDefaultsSettingsRepository(defaults: defaults)
        let settings = AppSettings(snoozeMinutes: 12, defaultSound: .digital, use24HourClock: true, showBannerInForeground: false)

        repository.save(settings)

        XCTAssertEqual(UserDefaultsSettingsRepository(defaults: defaults).load(), settings)
    }
}
