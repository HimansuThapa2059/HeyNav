import AppKit
import EventKit
import Foundation
import Observation

struct Meeting: Equatable, Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    var joinURL: URL?
    var color: NSColor?

    func isUnderway(at now: Date) -> Bool { startDate <= now && now < endDate }

    /// "now", "in 12 min", "3:00 PM", "Tomorrow 3:00 PM", "Thu 3:00 PM" or "4 Jan 3:00 PM":
    /// a bare time is only ever used for today.
    func timing(at now: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        if isUnderway(at: now) { return "now" }

        let seconds = startDate.timeIntervalSince(now)
        if seconds > 0, seconds <= 60 * 60 { return "in \(Int((seconds / 60).rounded(.up))) min" }

        var style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        let time = startDate.formatted(style.hour().minute())
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: startDate)
        ).day ?? 0

        switch days {
        case 0: return time
        case 1: return "Tomorrow \(time)"
        case 2...6: style = style.weekday(.abbreviated)
        default: style = style.day().month(.abbreviated)
        }
        return "\(startDate.formatted(style)) \(time)"
    }

    /// The one worth showing in the menu bar. A meeting that began a while ago gives way to
    /// the next one, or a day-long block would hide everything after it.
    static func mostRelevant(in meetings: [Meeting], at now: Date) -> Meeting? {
        let current = meetings.filter { $0.endDate > now }.sorted { $0.startDate < $1.startDate }
        return current.first { $0.startDate > now.addingTimeInterval(-10 * 60) } ?? current.first
    }

    private static let videoHosts = [
        "zoom.us", "meet.google.com", "teams.microsoft.com", "teams.live.com", "webex.com", "whereby.com"
    ]

    static func joinURL(in texts: [String?]) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return nil
        }
        for text in texts.compactMap({ $0 }) {
            let matches = detector.matches(in: text, range: NSRange(text.startIndex..., in: text))
            for url in matches.compactMap(\.url) {
                guard url.scheme?.lowercased() == "https", let host = url.host()?.lowercased() else { continue }
                if videoHosts.contains(where: { host == $0 || host.hasSuffix(".\($0)") }) { return url }
            }
        }
        return nil
    }
}

@Observable
final class MeetingMonitor {
    enum Access {
        case notDetermined
        case denied
        case granted
    }

    private(set) var access: Access
    private(set) var meetings: [Meeting] = []
    private(set) var now = Date()

    private static let tickInterval: TimeInterval = 60

    @ObservationIgnored private let settings: MeetingSettings
    @ObservationIgnored private let store = EKEventStore()
    @ObservationIgnored private var changeObserver: (any NSObjectProtocol)?
    @ObservationIgnored private var wakeObserver: (any NSObjectProtocol)?
    @ObservationIgnored private var tickTimer: Timer?

    init(settings: MeetingSettings) {
        self.settings = settings
        access = Self.currentAccess()

        changeObserver = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: store,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }

        // Fires on the minute, in step with the clock beside it.
        let nextMinute = Date(timeIntervalSinceReferenceDate:
            (Date().timeIntervalSinceReferenceDate / 60).rounded(.down) * 60 + 60)
        let timer = Timer(fire: nextMinute, interval: Self.tickInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        RunLoop.main.add(timer, forMode: .common)
        tickTimer = timer

        observeSettings()
        refresh()
    }

    private func observeSettings() {
        withObservationTracking {
            _ = settings.window
            _ = settings.customDays
        } onChange: {
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.observeSettings()
                self.refresh()
            }
        }
    }

    isolated deinit {
        tickTimer?.invalidate()
        if let changeObserver {
            NotificationCenter.default.removeObserver(changeObserver)
        }
        if let wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver)
        }
    }

    private static func currentAccess() -> Access {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return .granted
        case .notDetermined:
            return .notDetermined
        default:
            return .denied
        }
    }

    func requestAccess() async {
        guard access == .notDetermined else { return }
        _ = try? await store.requestFullAccessToEvents()
        refresh()
    }

    func refresh() {
        now = Date()
        let latestAccess = Self.currentAccess()
        if latestAccess != access { access = latestAccess }

        let latest = access == .granted ? fetch() : []
        if latest != meetings { meetings = latest }
    }

    private func fetch() -> [Meeting] {
        let window = settings.interval(from: now)
        let predicate = store.predicateForEvents(withStart: window.start, end: window.end, calendars: nil)

        return store.events(matching: predicate)
            .filter { event in
                !event.isAllDay && event.status != .canceled
                    && event.attendees?.contains { $0.isCurrentUser && $0.participantStatus == .declined } != true
            }
            .compactMap { event -> Meeting? in
                guard let start = event.startDate, let end = event.endDate, end > now,
                      let title = event.title, !title.isEmpty
                else { return nil }
                return Meeting(
                    // Every occurrence of a repeating event shares its identifier.
                    id: "\(event.calendarItemIdentifier)-\(start.timeIntervalSinceReferenceDate)",
                    title: title,
                    startDate: start,
                    endDate: end,
                    joinURL: Meeting.joinURL(in: [event.url?.absoluteString, event.location, event.notes]),
                    color: event.calendar?.color
                )
            }
            .sorted { $0.startDate < $1.startDate }
    }

    func openCalendarPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    var statusBarText: String {
        guard let next = Meeting.mostRelevant(in: meetings, at: now) else { return "—" }
        let title = next.title.count > 20 ? next.title.prefix(19) + "…" : next.title[...]
        return "\(title) · \(next.timing(at: now))"
    }

    var emptyText: String { settings.emptyDescription }
}
