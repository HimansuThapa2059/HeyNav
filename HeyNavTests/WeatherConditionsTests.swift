import Foundation
import Testing
@testable import HeyNav

struct WeatherConditionsTests {
    /// Recorded from api.open-meteo.com, trimmed to the fields used.
    private let response = Data("""
    {"current":{"time":"2026-12-28T10:00","interval":900,"temperature_2m":19.9,"apparent_temperature":18.6,\
    "weather_code":3,"is_day":1},"daily":{"time":["2026-12-28"],"temperature_2m_max":[19.7],"temperature_2m_min":[12.2]}}
    """.utf8)

    @Test func decodesAForecast() throws {
        #expect(try WeatherConditions.decode(response) == WeatherConditions(
            temperature: 20, feelsLike: 19, code: 3, isDay: true, high: 20, low: 12
        ))
    }

    @Test func anErrorBodyThrows() {
        #expect(throws: (any Error).self) {
            try WeatherConditions.decode(Data(#"{"error":true,"reason":"x"}"#.utf8))
        }
    }

    @Test(arguments: [0, 1, 2, 3, 45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67,
                      71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 99])
    func everyDocumentedCodeHasASummary(code: Int) {
        let conditions = WeatherConditions(temperature: 0, feelsLike: 0, code: code, isDay: true, high: nil, low: nil)
        #expect(conditions.summary != "—")
        #expect(conditions.symbolName != "thermometer.medium")
    }
}
