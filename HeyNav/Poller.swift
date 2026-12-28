import AppKit
import Foundation

/// Repeats a fetch: at `interval` after a success, and on a short, growing delay after a
/// failure, so a login before Wi-Fi is up doesn't leave the menu bar blank for half an hour.
final class Poller {
    private let interval: Duration
    private let fetchSucceeds: () async -> Bool
    private var task: Task<Void, Never>?
    private var wakeObserver: (any NSObjectProtocol)?

    init(interval: Duration, fetchSucceeds: @escaping () async -> Bool) {
        self.interval = interval
        self.fetchSucceeds = fetchSucceeds

        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.restart() }
        }
        restart()
    }

    isolated deinit {
        task?.cancel()
        if let wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver)
        }
    }

    func restart() {
        task?.cancel()
        task = Task { [interval, fetchSucceeds] in
            var failures = 0
            while !Task.isCancelled {
                failures = await fetchSucceeds() ? 0 : failures + 1
                let delay = failures == 0 ? interval : Self.retryDelay(afterFailures: failures)
                try? await Task.sleep(for: delay)
            }
        }
    }

    static func retryDelay(afterFailures failures: Int) -> Duration {
        .seconds(15 * (1 << min(max(failures - 1, 0), 4)))
    }
}

enum HTTP {
    /// `URLSession` treats a 500 as success; this doesn't.
    static func get(_ url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            throw URLError(.badServerResponse)
        }
        return data
    }
}
