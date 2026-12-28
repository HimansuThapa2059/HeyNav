import SwiftUI

struct ContentView: View {
    let dateSettings: DateDisplaySettings
    let dayObserver: DayObserver
    let batteryMonitor: BatteryMonitor
    let weatherMonitor: WeatherMonitor
    let airQualityMonitor: AirQualityMonitor
    let weatherSettings: WeatherSettings
    let meetingMonitor: MeetingMonitor
    let onOpenSettings: (_ choosingCity: Bool) -> Void
    let onOpenURL: (URL) -> Void

    private static let meetingLimit = 5
    private static let weekdaysNepali = [
        "आइतबार", "सोमबार", "मंगलबार", "बुधबार", "बिहीबार", "शुक्रबार", "शनिबार"
    ]

    @State private var showsAllMeetings = false

    private var devanagari: Bool { dateSettings.dateStyle.usesDevanagari }

    var body: some View {
        VStack(spacing: 14) {
            today
            stats
            MonthView(today: dayObserver.today, devanagari: devanagari)
                .id(dayObserver.today)
            Divider()
            meetings
            Divider()
            footer
        }
        .padding(16)
        .frame(width: 300)
    }

    private var today: some View {
        let date = NepaliDate.from(adDate: dayObserver.today)
        let weekday = Calendar(identifier: .gregorian).component(.weekday, from: dayObserver.today) - 1
        return VStack(spacing: 0) {
            Text(devanagari ? Self.weekdaysNepali[weekday] : dayObserver.today.formatted(.dateTime.weekday(.wide)))
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            Text(date.map { NepaliDate.digits($0.day, devanagari: devanagari) } ?? "—")
                .font(.system(size: 60, weight: .semibold))
            if let date {
                Text("\(NepaliDate.monthName(date.month, devanagari: devanagari)) \(NepaliDate.digits(date.year, devanagari: devanagari))")
                    .font(.system(size: 17, weight: .medium))
            }
            Text(dayObserver.today.formatted(date: .long, time: .omitted))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .padding(.top, 3)
        }
        .accessibilityElement(children: .combine)
    }

    private var stats: some View {
        HStack(spacing: 10) {
            if let place = weatherSettings.place {
                stat(weatherMonitor.statusBarText, help: weatherDetail(place)) {
                    Image(systemName: weatherMonitor.symbolName)
                }
                separator
                stat(airQualityMonitor.statusBarText, help: airQualityMonitor.band.map { "Air quality: \($0.label)" } ?? "Air quality unavailable") {
                    Image(systemName: airQualityMonitor.symbolName)
                }
            } else {
                Button("Add weather…") { onOpenSettings(true) }.controlSize(.small)
            }
            if batteryMonitor.hasBattery {
                separator
                stat("\(batteryMonitor.level)%", help: batteryMonitor.isCharging ? "Charging" : "Battery") {
                    BatteryIcon(level: batteryMonitor.level, isCharging: batteryMonitor.isCharging)
                }
            }
        }
        .font(.system(size: 13))
    }

    private var separator: some View {
        Rectangle().frame(width: 1, height: 13).opacity(0.4)
    }

    private func stat(_ value: String, help: String, @ViewBuilder icon: () -> some View) -> some View {
        HStack(spacing: 5) {
            icon()
            Text(value).monospacedDigit()
        }
        .help(help)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(help), \(value)")
    }

    private func weatherDetail(_ place: WeatherSettings.Place) -> String {
        guard let conditions = weatherMonitor.conditions else { return "\(place.name): weather unavailable" }
        var parts = ["\(place.name): \(conditions.summary)", "feels like \(conditions.feelsLike)°"]
        if let high = conditions.high, let low = conditions.low { parts.append("high \(high)°, low \(low)°") }
        return parts.joined(separator: ", ")
    }

    @ViewBuilder
    private var meetings: some View {
        switch meetingMonitor.access {
        case .notDetermined:
            prompt("Show your upcoming meetings here", symbol: "calendar.badge.clock", button: "Connect") {
                Task { await meetingMonitor.requestAccess() }
            }
        case .denied:
            prompt("HeyNav can’t read your calendar", symbol: "calendar.badge.exclamationmark", button: "Allow…") {
                meetingMonitor.openCalendarPrivacySettings()
            }
        case .granted:
            if let next = Meeting.mostRelevant(in: meetingMonitor.meetings, at: meetingMonitor.now) {
                let others = meetingMonitor.meetings.filter { $0.id != next.id }
                VStack(alignment: .leading, spacing: 8) {
                    if showsAllMeetings {
                        ForEach(meetingMonitor.meetings.prefix(Self.meetingLimit)) { meetingRow($0) }
                    } else {
                        meetingRow(next)
                    }
                    if !others.isEmpty {
                        Button(showsAllMeetings ? "Show less" : "\(others.count) more") { showsAllMeetings.toggle() }
                            .buttonStyle(.plain)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .padding(.leading, 11)
                    }
                }
            } else {
                Text(meetingMonitor.emptyText)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func meetingRow(_ meeting: Meeting) -> some View {
        HStack(spacing: 8) {
            Capsule()
                .fill(meeting.color.map { Color(nsColor: $0) } ?? .accentColor)
                .frame(width: 3, height: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(meeting.title)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                Text(meetingDetail(meeting))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if let url = meeting.joinURL {
                Button("Join") { onOpenURL(url) }
                    .controlSize(.small)
                    .help(url.absoluteString)
            }
        }
    }

    private func meetingDetail(_ meeting: Meeting) -> String {
        let now = meetingMonitor.now
        guard meeting.isUnderway(at: now) else {
            return meeting.timing(at: now).prefix(1).uppercased() + meeting.timing(at: now).dropFirst()
        }
        return "Now, until \(meeting.endDate.formatted(date: .omitted, time: .shortened))"
    }

    private func prompt(
        _ text: String, symbol: String, button: String, action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol).foregroundStyle(.secondary)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(button, action: action).controlSize(.small)
        }
    }

    private var footer: some View {
        HStack {
            Button { onOpenSettings(false) } label: { Label("Settings", systemImage: "gearshape") }
            Spacer()
            Button { NSApp.terminate(nil) } label: { Label("Quit", systemImage: "power") }
        }
        .buttonStyle(.borderless)
        .font(.system(size: 12))
    }
}
