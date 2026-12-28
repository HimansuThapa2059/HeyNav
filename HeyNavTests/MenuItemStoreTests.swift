import Foundation
import Testing
@testable import HeyNav

struct MenuItemStoreTests {
    /// A throwaway suite per test. These run inside the app's test host, so touching
    /// `UserDefaults.standard` would read and overwrite the real app's pinned items.
    private func makeDefaults() -> UserDefaults {
        let suite = "HeyNavTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test func anItemNeedingSetupCannotBePinned() {
        let store = MenuItemStore(defaults: makeDefaults(), isSetUp: { $0 != .weather })
        let weather = store.items.first { $0.id == .weather }!

        #expect(store.needsSetup(weather))
        #expect(store.canPin(weather) == false)
        store.togglePin(.weather)
        #expect(store.items.first { $0.id == .weather }?.isPinned == false)

        store.togglePin(.battery)
        #expect(store.items.first { $0.id == .battery }?.isPinned == true)
    }

    @Test func becomingSetUpMakesAnItemPinnable() {
        var configured = false
        let store = MenuItemStore(defaults: makeDefaults(), isSetUp: { $0 != .weather || configured })
        store.togglePin(.weather)
        #expect(store.items.first { $0.id == .weather }?.isPinned == false)

        configured = true
        store.togglePin(.weather)
        #expect(store.items.first { $0.id == .weather }?.isPinned == true)
    }

    @Test func aSavedPinForAnUnsetItemIsDroppedOnLoad() {
        let defaults = makeDefaults()
        defaults.set(["weather", "battery"], forKey: "pinnedItems")

        let store = MenuItemStore(defaults: defaults, isSetUp: { $0 != .weather })
        #expect(store.items.first { $0.id == .weather }?.isPinned == false)
        #expect(store.items.first { $0.id == .battery }?.isPinned == true)
    }

    @Test func nothingIsPinnedOnFirstRun() {
        let store = MenuItemStore(defaults: makeDefaults())
        #expect(store.items.allSatisfy { !$0.isPinned })
    }

    @Test func aWidgetAndThreeIconsCanBePinnedTogether() {
        let store = MenuItemStore(defaults: makeDefaults())
        store.togglePin(.nepaliDate)
        store.togglePin(.battery)
        store.togglePin(.weather)

        #expect(store.pinnedCount(for: .widget) == 1)
        #expect(store.pinnedCount(for: .icon) == 2)
    }

    @Test func sizeLimitsAreEnforcedIndependently() {
        let store = MenuItemStore(defaults: makeDefaults())
        store.togglePin(.nepaliDate)
        store.togglePin(.meeting)
        #expect(store.pinnedCount(for: .widget) == MenuItemStore.widgetPinLimit)
        #expect(store.items.first { $0.id == .meeting }?.isPinned == false)
    }

    @Test func unpinningFreesTheSlot() {
        let store = MenuItemStore(defaults: makeDefaults())
        store.togglePin(.nepaliDate)
        store.togglePin(.meeting)
        store.togglePin(.nepaliDate)
        store.togglePin(.meeting)
        #expect(store.items.first { $0.id == .meeting }?.isPinned == true)
    }

    @Test func pinsSurviveAReload() {
        let defaults = makeDefaults()
        let store = MenuItemStore(defaults: defaults)
        store.togglePin(.nepaliDate)
        store.togglePin(.battery)

        let reloaded = MenuItemStore(defaults: defaults)
        let pinned = Set(reloaded.items.filter(\.isPinned).map(\.id))
        #expect(pinned == [.nepaliDate, .battery])
    }

    @Test func aStaleOverLimitBlobIsClampedOnLoad() {
        let defaults = makeDefaults()
        defaults.set(["battery", "weather", "nepaliDate", "meeting"], forKey: "pinnedItems")

        let store = MenuItemStore(defaults: defaults)
        #expect(store.pinnedCount(for: .icon) <= MenuItemStore.iconPinLimit)
        #expect(store.pinnedCount(for: .widget) <= MenuItemStore.widgetPinLimit)
    }

    @Test func unknownIdentifiersAreIgnored() {
        let defaults = makeDefaults()
        defaults.set(["network", "battery"], forKey: "pinnedItems")
        let store = MenuItemStore(defaults: defaults)
        #expect(store.items.filter(\.isPinned).map(\.id) == [.battery])
    }

    @Test func movingAnItemSurvivesAReloadAndKeepsPins() {
        let defaults = makeDefaults()
        let store = MenuItemStore(defaults: defaults)
        store.togglePin(.nepaliDate)
        store.togglePin(.weather)
        store.togglePin(.battery)
        store.move(.battery, to: 2)
        #expect(store.items.map(\.id) == [.nepaliDate, .meeting, .battery, .weather, .airQuality])

        let reloaded = MenuItemStore(defaults: defaults)
        #expect(reloaded.items.map(\.id) == store.items.map(\.id))
        #expect(reloaded.items.filter(\.isPinned).map(\.id) == [.nepaliDate, .battery, .weather])
    }

    @Test func movingPastTheEndsStopsThere() {
        let store = MenuItemStore(defaults: makeDefaults())
        store.move(.weather, to: 99)
        #expect(store.items.last?.id == .weather)
        store.move(.weather, to: -5)
        #expect(store.items.map(\.id) == [.nepaliDate, .meeting, .weather, .airQuality, .battery])
        #expect(store.items.count == MenuItemID.allCases.count)
    }

    @Test func anItemMissingFromTheSavedOrderIsStillListed() {
        let defaults = makeDefaults()
        defaults.set(["battery", "removedItem", "nepaliDate"], forKey: "itemOrder")
        let store = MenuItemStore(defaults: defaults)
        #expect(store.items.map(\.id) == [.nepaliDate, .meeting, .battery, .weather, .airQuality])
    }

    @Test func choosingTheMeetingReplacesTheDate() {
        let store = MenuItemStore(defaults: makeDefaults())
        store.togglePin(.weather)
        store.pinnedWidget = .nepaliDate
        store.pinnedWidget = .meeting
        #expect(store.items.filter(\.isPinned).map(\.id) == [.meeting, .weather])
        store.pinnedWidget = nil
        #expect(store.items.filter(\.isPinned).map(\.id) == [.weather])
    }
}
