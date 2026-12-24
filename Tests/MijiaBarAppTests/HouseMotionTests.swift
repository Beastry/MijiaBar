import Testing
@testable import MijiaBarApp

@Suite @MainActor struct HouseMotionTests {
    @Test func airflowAnimationRespectsReduceMotion() {
        #expect(HouseAirflow.shouldAnimate(reduceMotion: false))
        #expect(!HouseAirflow.shouldAnimate(reduceMotion: true))
    }

    @Test func applianceAnimationRespectsRoleStateAndReduceMotion() {
        for role in ["washer", "water-heater", "fridge"] {
            for on in [false, true] {
                for busy in [false, true] {
                    for reduceMotion in [false, true] {
                        let expected = !reduceMotion && on && busy && (role == "washer" || role == "water-heater")
                        #expect(HouseApplianceOverlay.shouldAnimate(role: role, on: on, busy: busy, reduceMotion: reduceMotion) == expected)
                    }
                }
            }
        }
    }

    @Test func curtainAnimationUsesMotionTokenUnlessReduced() {
        #expect(HouseMotion.curtainAnimation(reduceMotion: false) != nil)
        #expect(HouseMotion.curtainAnimation(reduceMotion: true) == nil)
    }
}
