import CoreGraphics
import Testing
@testable import HeyNav

struct BatteryDisplayTests {
    /// Regression: a stepped glyph once made a dying battery look like a half-full one.
    @Test func fillFollowsTheExactLevel() {
        #expect(BatteryIcon.fillFraction(forLevel: 0) == 0)
        #expect(BatteryIcon.fillFraction(forLevel: 20) == 0.2)
        #expect(BatteryIcon.fillFraction(forLevel: 100) == 1)
        #expect(BatteryIcon.fillFraction(forLevel: 140) == 1)
        #expect(BatteryIcon.fillFraction(forLevel: -5) == 0)
    }
}
