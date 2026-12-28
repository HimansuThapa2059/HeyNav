import Foundation
import Testing
@testable import HeyNav

struct FirstRunTests {
    private func makeDefaults() -> UserDefaults {
        let suite = "HeyNavTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test func startsWithTheDateWeatherAndAirQuality() {
        let defaults = makeDefaults()
        FirstRun.prepare(defaults)

        #expect(MenuItemStore(defaults: defaults).items.filter(\.isPinned).map(\.id) == [.nepaliDate, .weather, .airQuality])
        #expect(DateDisplaySettings(defaults: defaults).dateStyle == .englishNamed)
        #expect(WeatherSettings(defaults: defaults).place?.name == "Kathmandu")
    }

    @Test func existingSettingsAreLeftAlone() {
        let defaults = makeDefaults()
        MenuItemStore(defaults: defaults).togglePin(.battery)
        FirstRun.prepare(defaults)

        #expect(MenuItemStore(defaults: defaults).items.filter(\.isPinned).map(\.id) == [.battery])
        #expect(WeatherSettings(defaults: defaults).place == nil)
    }

    @Test func clearedSettingsStayCleared() {
        let defaults = makeDefaults()
        FirstRun.prepare(defaults)
        WeatherSettings(defaults: defaults).place = nil
        let store = MenuItemStore(defaults: defaults)
        store.items.filter(\.isPinned).forEach { store.togglePin($0.id) }
        FirstRun.prepare(defaults)

        #expect(WeatherSettings(defaults: defaults).place == nil)
        #expect(MenuItemStore(defaults: defaults).items.allSatisfy { !$0.isPinned })
    }
}
