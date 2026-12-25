import Testing
import CoreGraphics
@testable import MijiaBarApp

@Suite @MainActor struct MotionTests {
    @Test func spinRespectsReduceMotion() {
        for active in [false, true] {
            for reduceMotion in [false, true] {
                #expect(Spin.shouldSpin(active: active, reduceMotion: reduceMotion) == (active && !reduceMotion))
            }
        }
    }

    @Test func rippleIsHiddenWithReduceMotion() {
        #expect(Ripple.shouldShow(reduceMotion: false))
        #expect(!Ripple.shouldShow(reduceMotion: true))
    }

    @Test func pressScaleRespectsReduceMotion() {
        for isPressed in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = isPressed && !reduceMotion ? 0.95 : 1
                #expect(PressableStyle.pressScale(isPressed: isPressed, scale: 0.95, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func pressAnimationRespectsReduceMotion() {
        #expect(PressableStyle.pressAnimation(reduceMotion: false) != nil)
        #expect(PressableStyle.pressAnimation(reduceMotion: true) == nil)
    }

    @Test func staggerAnimationRespectsEnabledAndReduceMotion() {
        for enabled in [false, true] {
            for reduceMotion in [false, true] {
                #expect(StaggerIn.shouldAnimate(enabled: enabled, reduceMotion: reduceMotion) == (enabled && !reduceMotion))
            }
        }
    }

    @Test func staggerOffsetRespectsShownAndReduceMotion() {
        for shown in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = shown || reduceMotion ? 0 : 8
                #expect(StaggerIn.yOffset(shown: shown, reduceMotion: reduceMotion) == expected)
            }
        }
    }
}
