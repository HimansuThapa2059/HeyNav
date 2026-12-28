import Foundation
import Observation

struct WeatherConditions: Equatable {
    let temperature: Int
    let feelsLike: Int
    let code: Int
    let isDay: Bool
    let high: Int?
    let low: Int?

    /// WMO weather codes, as Open-Meteo reports them.
    var summary: String {
        switch code {
        case 0: return isDay ? "Sunny" : "Clear"
        case 1: return "Mostly clear"
        case 2: return "Partly cloudy"
        case 3: return "Cloudy"
        case 45, 48: return "Fog"
        case 51...57: return "Drizzle"
        case 61...67: return "Rain"
        case 71...77: return "Snow"
        case 80...82: return "Showers"
        case 85, 86: return "Snow showers"
        case 95...99: return "Thunderstorm"
        default: return "—"
        }
    }

    var symbolName: String {
        switch code {
        case 0, 1: return isDay ? "sun.max" : "moon.stars"
        case 2: return isDay ? "cloud.sun" : "cloud.moon"
        case 3: return "cloud"
        case 45, 48: return "cloud.fog"
        case 51...57: return "cloud.drizzle"
        case 61...67: return "cloud.rain"
        case 71...77, 85, 86: return "cloud.snow"
        case 80...82: return "cloud.heavyrain"
        case 95...99: return "cloud.bolt.rain"
        default: return "thermometer.medium"
        }
    }

    static func decode(_ data: Data) throws -> WeatherConditions {
        let forecast = try JSONDecoder().decode(Forecast.self, from: data)
        let current = forecast.current
        return WeatherConditions(
            temperature: Int(current.temperature_2m.rounded()),
            feelsLike: Int(current.apparent_temperature.rounded()),
            code: current.weather_code,
            isDay: current.is_day == 1,
            high: forecast.daily.temperature_2m_max.first.flatMap { $0 }.map { Int($0.rounded()) },
            low: forecast.daily.temperature_2m_min.first.flatMap { $0 }.map { Int($0.rounded()) }
        )
    }

    private struct Forecast: Decodable {
        struct Current: Decodable {
            let temperature_2m: Double
            let apparent_temperature: Double
            let weather_code: Int
            let is_day: Int
        }
        struct Daily: Decodable {
            let temperature_2m_max: [Double?]
            let temperature_2m_min: [Double?]
        }
        let current: Current
        let daily: Daily
    }
}

@Observable
final class WeatherMonitor {
    private(set) var conditions: WeatherConditions?

    static let maximumAge: TimeInterval = 3 * 60 * 60

    @ObservationIgnored private let settings: WeatherSettings
    @ObservationIgnored private var poller: Poller?
    @ObservationIgnored private var updatedAt = Date.distantPast

    init(settings: WeatherSettings) {
        self.settings = settings
        poller = Poller(interval: .seconds(1800)) { [weak self] in await self?.refresh() ?? true }
        observeSettings()
    }

    var symbolName: String { conditions?.symbolName ?? "cloud.sun" }
    var statusBarText: String { conditions.map { "\($0.temperature)°" } ?? "—" }

    private func observeSettings() {
        withObservationTracking {
            _ = settings.place
            _ = settings.unit
        } onChange: {
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.observeSettings()
                // The old reading is for another city or in another unit.
                self.conditions = nil
                self.poller?.restart()
            }
        }
    }

    private func refresh() async -> Bool {
        guard let url = forecastURL else {
            conditions = nil
            return true
        }
        do {
            let latest = try WeatherConditions.decode(await HTTP.get(url))
            try Task.checkCancellation()
            conditions = latest
            updatedAt = .now
            return true
        } catch {
            if !Task.isCancelled, Date.now.timeIntervalSince(updatedAt) > Self.maximumAge { conditions = nil }
            return false
        }
    }

    private var forecastURL: URL? {
        guard let place = settings.place else { return nil }
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(place.latitude)),
            URLQueryItem(name: "longitude", value: String(place.longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,apparent_temperature,weather_code,is_day"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "forecast_days", value: "1"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "temperature_unit", value: settings.unit.apiValue)
        ]
        return components?.url
    }
}
