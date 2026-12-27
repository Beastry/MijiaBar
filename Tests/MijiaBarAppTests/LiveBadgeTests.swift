import Testing
import CoreGraphics
@testable import MijiaBarApp

@Suite @MainActor struct LiveBadgeTests {
    @Test func pulseStateRespectsReduceMotion() {
        for reduceMotion in [false, true] {
            #expect(LiveBadge.shouldPulse(reduceMotion: reduceMotion) == !reduceMotion)
        }
    }

    @Test func pulseAnimationRespectsReduceMotion() {
        for reduceMotion in [false, true] {
            #expect((LiveBadge.pulseAnimation(reduceMotion: reduceMotion) != nil) == !reduceMotion)
        }
    }

    @Test func haloScaleRespectsPulsingAndReduceMotion() {
        for pulsing in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = !reduceMotion && pulsing ? 2.2 : 1
                #expect(LiveBadge.haloScale(pulsing: pulsing, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func haloOpacityRespectsPulsingAndReduceMotion() {
        for pulsing in [false, true] {
            for reduceMotion in [false, true] {
                let expected: Double = reduceMotion ? 0 : (pulsing ? 0 : 0.6)
                #expect(LiveBadge.haloOpacity(pulsing: pulsing, reduceMotion: reduceMotion) == expected)
            }
        }
    }
}
