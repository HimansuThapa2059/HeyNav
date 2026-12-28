import Foundation
import Testing
@testable import HeyNav

struct LaunchPlanTests {
    private func plan(
        supervised: Bool = false, standalone: Bool = false, copy: Bool = false, login: Bool = false
    ) -> LaunchPlan {
        .decide(isSupervised: supervised, isStandaloneRelaunch: standalone, hasRunningCopy: copy, opensAtLogin: login)
    }

    @Test func runsWhenNothingElseIsGoingOn() {
        #expect(plan() == .run)
    }

    @Test func aCopyOpenedByHandHandsOverToTheAgent() {
        #expect(plan(login: true) == .handOffToAgent)
    }

    /// The agent's copy starts while the one handing over is still up. If it yielded, both
    /// would exit and leave nothing in the menu bar.
    @Test func theAgentsCopyAlwaysRuns() {
        #expect(plan(supervised: true, copy: true, login: true) == .run)
    }

    @Test func aSecondCopyYields() {
        #expect(plan(copy: true) == .yieldToRunningCopy)
        #expect(plan(copy: true, login: true) == .yieldToRunningCopy)
    }

    /// Turning the setting off opens a copy that must outlive the agent's.
    @Test func aStandaloneRelaunchIgnoresTheAgent() {
        #expect(plan(standalone: true, copy: true, login: true) == .run)
    }

    @Test func retriesBackOffAndLevelOut() {
        #expect((1...7).map { Poller.retryDelay(afterFailures: $0) }
            == [15, 30, 60, 120, 240, 240, 240].map { .seconds($0) })
    }
}
