import Foundation

enum FirstRun {
    static func prepare(_ defaults: UserDefaults = .standard) {
        let keys = [MenuItemStore.storageKey, DateDisplaySettings.storageKey, WeatherSettings.placeKey]
        let isNewInstall = keys.allSatisfy { defaults.object(forKey: $0) == nil }
        guard isNewInstall else { return }

        DateDisplaySettings(defaults: defaults).dateStyle = .englishNamed
        WeatherSettings(defaults: defaults).place = .init(name: "Kathmandu", latitude: 27.70169, longitude: 85.3206)
        let store = MenuItemStore(defaults: defaults)
        [.nepaliDate, .weather, .airQuality].forEach(store.togglePin)
    }
}
