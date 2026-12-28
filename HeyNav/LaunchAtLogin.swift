import AppKit
import Foundation
import Observation
import ServiceManagement

enum LaunchPlan: Equatable {
    case run
    case yieldToRunningCopy
    case handOffToAgent

    static func decide(
        isSupervised: Bool,
        isStandaloneRelaunch: Bool,
        hasRunningCopy: Bool,
        opensAtLogin: Bool
    ) -> LaunchPlan {
        if isSupervised || isStandaloneRelaunch { return .run }
        if hasRunningCopy { return .yieldToRunningCopy }
        return opensAtLogin ? .handOffToAgent : .run
    }
}

/// Opens HeyNav at login and keeps it running.
///
/// `SMAppService.mainApp` only acts at login: once the process dies, nothing brings it back
/// until the next one. A launchd agent with `KeepAlive` restarts it after a crash or a kill,
/// but not after Quit, which exits cleanly.
///
/// launchd only restarts copies it started, so a copy opened from Finder hands over to the
/// agent and exits.
@Observable
final class LaunchAtLogin {
    static let agentLabel = "com.himansuthapa2059.heynav.agent"
    private static let standaloneKey = "standaloneRelaunch"
    private static let reopenSettingsKey = "reopenSettings"

    /// Debug builds share the agent's label, so registering one would hijack the installed app.
    #if DEBUG
    static let isSupported = false
    #else
    static let isSupported = true
    #endif

    private(set) var isEnabled = false
    private(set) var needsApproval = false
    private(set) var isBusy = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let agent = SMAppService.agent(plistName: "\(agentLabel).plist")
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        refresh()
    }

    static var isSupervised: Bool {
        ProcessInfo.processInfo.environment["XPC_SERVICE_NAME"] == agentLabel
    }

    private static var hasRunningCopy: Bool {
        guard let identifier = Bundle.main.bundleIdentifier else { return false }
        return NSRunningApplication.runningApplications(withBundleIdentifier: identifier)
            .contains { $0.processIdentifier != getpid() && !$0.isTerminated }
    }

    func refresh() {
        guard Self.isSupported else { return }
        // `mainApp` is how 1.0 registered; it counts until it has been migrated.
        isEnabled = agent.status == .enabled || SMAppService.mainApp.status == .enabled
        needsApproval = agent.status == .requiresApproval
    }

    func launchPlan() -> LaunchPlan {
        LaunchPlan.decide(
            isSupervised: Self.isSupervised,
            isStandaloneRelaunch: consume(Self.standaloneKey),
            hasRunningCopy: Self.hasRunningCopy,
            opensAtLogin: isEnabled
        )
    }

    /// True once, in the copy that replaced one whose Settings window was open.
    func shouldReopenSettings() -> Bool { consume(Self.reopenSettingsKey) }

    /// Starts the agent's copy. Returns true when it is up and this process should exit.
    /// Usually instant, but around 15 seconds on the first launch after an update.
    func handOffToAgent() async -> Bool {
        let wasLegacy = SMAppService.mainApp.status == .enabled

        // launchd only starts the exact build it recorded, and an ad-hoc signature changes with
        // every update. A stale record is dropped when launchd's second try is refused, about
        // 10 seconds in; registering again before then restarts that wait, after it works.
        for _ in 0..<3 {
            if agent.status == .enabled { try? await agent.unregister() }
            do {
                try await registerAgent()
            } catch {
                errorMessage = error.localizedDescription
                break
            }
            if wasLegacy { try? await SMAppService.mainApp.unregister() }
            if await runningCopyAppears(within: .seconds(14)) {
                refresh()
                return true
            }
        }
        refresh()
        return false
    }

    private func runningCopyAppears(within limit: Duration) async -> Bool {
        let deadline = ContinuousClock.now + limit
        while ContinuousClock.now < deadline {
            if Self.hasRunningCopy { return true }
            try? await Task.sleep(for: .milliseconds(200))
        }
        return false
    }

    func setEnabled(_ enabled: Bool) async {
        guard Self.isSupported, !isBusy else { return }
        isBusy = true
        errorMessage = nil
        defer {
            isBusy = false
            refresh()
        }

        if enabled, Self.isSupervised {
            // Already the agent's copy: handing over would unregister, and so kill, this process.
            do { try agent.register() } catch { errorMessage = error.localizedDescription }
            return
        }

        if enabled {
            defaults.set(true, forKey: Self.reopenSettingsKey)
            if await handOffToAgent() {
                NSApp.terminate(nil)
            } else {
                defaults.removeObject(forKey: Self.reopenSettingsKey)
            }
            return
        }

        do {
            try? await SMAppService.mainApp.unregister()
            // Unregistering kills the agent's process, which may be this one, so an
            // independent copy has to be up first.
            if Self.isSupervised { try await openStandaloneCopy() }
            try await agent.unregister()
        } catch {
            defaults.removeObject(forKey: Self.standaloneKey)
            defaults.removeObject(forKey: Self.reopenSettingsKey)
            errorMessage = error.localizedDescription
        }
    }

    func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    /// launchd needs a moment to forget a job before it accepts the same one again.
    private func registerAgent() async throws {
        for attempt in 1... {
            do {
                return try agent.register()
            } catch {
                if attempt == 8 || agent.status == .requiresApproval { throw error }
                try await Task.sleep(for: .milliseconds(250))
            }
        }
    }

    private func openStandaloneCopy() async throws {
        defaults.set(true, forKey: Self.standaloneKey)
        defaults.set(true, forKey: Self.reopenSettingsKey)
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        _ = try await NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration)
    }

    private func consume(_ key: String) -> Bool {
        guard defaults.bool(forKey: key) else { return false }
        defaults.removeObject(forKey: key)
        return true
    }
}
