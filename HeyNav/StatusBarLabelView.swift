import SwiftUI

struct StatusBarLabelView: View {
    let store: MenuItemStore
    let dateSettings: DateDisplaySettings
    let dayObserver: DayObserver
    let batteryMonitor: BatteryMonitor
    let weatherMonitor: WeatherMonitor
    let airQualityMonitor: AirQualityMonitor
    let meetingMonitor: MeetingMonitor

    var pinnedItems: [MenuItem] {
        store.items.filter { $0.isPinned }
    }

    var body: some View {
        HStack(spacing: 8) {
            if pinnedItems.isEmpty {
                Image(systemName: "calendar")
            } else {
                ForEach(Array(pinnedItems.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        // Drawn, as a "|" character sits below the middle of the icons.
                        Rectangle()
                            .frame(width: 1, height: 13)
                            .opacity(0.4)
                    }
                    itemView(for: item)
                }
            }
        }
        .foregroundStyle(Color(nsColor: .labelColor))
        .padding(.horizontal, 4)
        .fixedSize()
    }

    @ViewBuilder
    private func itemView(for item: MenuItem) -> some View {
        switch item.id {
        case .nepaliDate:
            entry(
                NepaliDate.from(adDate: dayObserver.today)?.formatted(style: dateSettings.dateStyle) ?? "—",
                symbol: "calendar"
            )
        case .weather:
            entry(weatherMonitor.statusBarText, symbol: weatherMonitor.symbolName)
        case .airQuality:
            entry(airQualityMonitor.statusBarText, symbol: airQualityMonitor.symbolName)
        case .meeting:
            entry(meetingMonitor.statusBarText, symbol: "calendar.badge.clock")
        case .battery:
            entry("\(batteryMonitor.level)%") {
                BatteryIcon(level: batteryMonitor.level, isCharging: batteryMonitor.isCharging)
            }
        }
    }

    private func entry(_ value: String, @ViewBuilder icon: () -> some View) -> some View {
        HStack(spacing: 4) {
            icon()
            Text(value).monospacedDigit()
        }
    }

    private func entry(_ value: String, symbol: String) -> some View {
        entry(value) { Image(systemName: symbol) }
    }
}
