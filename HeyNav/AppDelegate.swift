import Cocoa
import SwiftUI
import Observation

final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private static let minimumStatusItemLength: CGFloat = 24

    let launchAtLogin = LaunchAtLogin()
    let dateSettings: DateDisplaySettings
    let weatherSettings: WeatherSettings
    let meetingSettings = MeetingSettings()
    lazy var store = MenuItemStore(isSetUp: { [unowned self] id in
        switch id {
        case .weather, .airQuality: return self.weatherSettings.isConfigured
        default: return true
        }
    })
    // Lazy so a copy that is about to hand over doesn't start fetching.
    lazy var dayObserver = DayObserver()
    lazy var batteryMonitor = BatteryMonitor()
    lazy var weatherMonitor = WeatherMonitor(settings: weatherSettings)
    lazy var airQualityMonitor = AirQualityMonitor(settings: weatherSettings)
    lazy var meetingMonitor = MeetingMonitor(settings: meetingSettings)

    private var settingsWindow: NSWindow?
    private var statusItem: NSStatusItem?
    private var popover: NSPopover?
    private let popoverAnchor = PopoverAnchor()
    private var popoverClosedAt = Date.distantPast
    private var hostingView: NSHostingView<StatusBarLabelView>?

    override init() {
        FirstRun.prepare()
        dateSettings = DateDisplaySettings()
        weatherSettings = WeatherSettings()
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // The unit tests are hosted in this app and need none of it on screen.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }

        // macOS may quietly quit apps that have no windows open, which is always the case here.
        ProcessInfo.processInfo.disableAutomaticTermination("HeyNav lives in the menu bar")
        ProcessInfo.processInfo.disableSuddenTermination()

        switch launchAtLogin.launchPlan() {
        case .run:
            start()
        case .yieldToRunningCopy:
            NSApp.terminate(nil)
        case .handOffToAgent:
            // Fill the menu bar meanwhile if it's slow, and stay if it never happens.
            let fallback = Task {
                try await Task.sleep(for: .seconds(2))
                start()
            }
            Task {
                if await launchAtLogin.handOffToAgent() {
                    fallback.cancel()
                    NSApp.terminate(nil)
                }
            }
        }
    }

    /// Opening HeyNav while it runs would otherwise do nothing visible, which reads as broken
    /// when the item is hidden behind the notch.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if statusItem != nil { showSettings() }
        return false
    }

    private func start() {
        guard statusItem == nil else { return }
        NSApp.mainMenu = Self.makeMainMenu()

        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.autosaveName = "HeyNav"
        self.statusItem = statusItem

        let hostingView = NSHostingView(rootView: StatusBarLabelView(
            store: store,
            dateSettings: dateSettings,
            dayObserver: dayObserver,
            batteryMonitor: batteryMonitor,
            weatherMonitor: weatherMonitor,
            airQualityMonitor: airQualityMonitor,
            meetingMonitor: meetingMonitor
        ))
        self.hostingView = hostingView

        if let button = statusItem.button {
            hostingView.autoresizingMask = [.width, .height]
            hostingView.frame = button.bounds
            button.addSubview(hostingView)
            button.setAccessibilityLabel("HeyNav")
            button.target = self
            button.action = #selector(togglePopover)
            button.sendAction(on: .leftMouseDown)
        }

        let content = NSHostingController(rootView: ContentView(
            dateSettings: dateSettings,
            dayObserver: dayObserver,
            batteryMonitor: batteryMonitor,
            weatherMonitor: weatherMonitor,
            airQualityMonitor: airQualityMonitor,
            weatherSettings: weatherSettings,
            meetingMonitor: meetingMonitor,
            onOpenSettings: { [weak self] in self?.showSettings(choosingCity: $0) },
            onOpenURL: { [weak self] url in
                self?.popover?.performClose(nil)
                NSWorkspace.shared.open(url)
            }
        ))
        content.sizingOptions = .preferredContentSize

        let popover = NSPopover()
        popover.behavior = .transient
        popover.delegate = self
        popover.contentViewController = content
        self.popover = popover

        scheduleResize()
        observeLabelContents()

        if launchAtLogin.shouldReopenSettings() { showSettings() }
    }

    private func observeLabelContents() {
        withObservationTracking {
            _ = store.items
            _ = dateSettings.dateStyle
            _ = dayObserver.today
            _ = batteryMonitor.level
            _ = batteryMonitor.isCharging
            _ = weatherMonitor.conditions
            _ = airQualityMonitor.index
            _ = meetingMonitor.statusBarText
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.scheduleResize()
                self.observeLabelContents()
            }
        }
    }

    private func scheduleResize() {
        DispatchQueue.main.async { [weak self] in
            self?.updateStatusItemSize()
        }
    }

    private func updateStatusItemSize() {
        // Resizing moves the item out from under an open popover; `popoverDidClose` catches up.
        guard let statusItem, let hostingView, popover?.isShown != true else { return }
        hostingView.layoutSubtreeIfNeeded()

        let newLength = max(hostingView.fittingSize.width + 4, Self.minimumStatusItemLength)
        guard abs(statusItem.length - newLength) > 0.5 else { return }
        statusItem.length = newLength
    }

    func popoverWillClose(_ notification: Notification) {
        popoverClosedAt = Date()
    }

    func popoverDidClose(_ notification: Notification) {
        if popover?.isShown != true { popoverAnchor.hide() }
        scheduleResize()
    }

    func showSettings(choosingCity: Bool = false) {
        popover?.performClose(nil)

        let window = settingsWindow ?? {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 460, height: 670),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = "HeyNav Settings"
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
            return window
        }()

        window.contentView = FirstMouseHostingView(
            rootView: SettingsView(
                isChoosingCity: choosingCity,
                store: store,
                settings: dateSettings,
                weatherSettings: weatherSettings,
                meetingSettings: meetingSettings,
                meetingMonitor: meetingMonitor,
                dayObserver: dayObserver,
                launchAtLogin: launchAtLogin
            )
        )
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        NSApp.activate()
    }

    @objc private func togglePopover() {
        guard let button = statusItem?.button, let popover else { return }
        // The click that closes a transient popover also arrives here, and would reopen it.
        let justClosed = Date().timeIntervalSince(popoverClosedAt) < 0.2
        if popover.isShown {
            popover.performClose(nil)
        } else if !justClosed {
            meetingMonitor.refresh()
            popoverAnchor.show(popover, below: button)
            NSApp.activate()
        }
    }

    /// Never drawn for a menu bar app, but without it ⌘V, ⌘A and ⌘W do nothing in Settings.
    /// There is deliberately no ⌘Q: it would make the menu bar item vanish by accident.
    private static func makeMainMenu() -> NSMenu {
        let menu = NSMenu()
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        let window = NSMenu(title: "Window")
        window.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        for submenu in [NSMenu(title: "HeyNav"), edit, window] {
            let item = NSMenuItem()
            item.submenu = submenu
            menu.addItem(item)
        }
        return menu
    }
}

private final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    required init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
