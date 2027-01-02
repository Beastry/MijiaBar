import Testing
import CoreGraphics
@testable import MijiaBarApp

@Suite @MainActor struct SliderMotionTests {
    @Test func tempSliderTrackScaleRespectsReduceMotion() {
        for active in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (active ? 1.25 : 1)
                #expect(TempSlider.trackScaleY(active: active, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func tempSliderKnobScaleRespectsReduceMotion() {
        for dragging in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (dragging ? 1.08 : 1)
                #expect(TempSlider.knobScale(dragging: dragging, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func tempSliderDotScaleRespectsReduceMotion() {
        for active in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (active ? 1 : 0.6)
                #expect(TempSlider.dotScale(active: active, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func tempSliderHaloScaleRespectsReduceMotion() {
        for dragging in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (dragging ? 1 : 0.8)
                #expect(TempSlider.haloScale(dragging: dragging, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func tempSliderValueAnimationRespectsReduceMotionAndDragging() {
        for dragging in [false, true] {
            for reduceMotion in [false, true] {
                let animation = TempSlider.valueAnimation(dragging: dragging, reduceMotion: reduceMotion)
                #expect((animation != nil) == (!dragging && !reduceMotion))
            }
        }
    }

    @Test func tempSliderStateAnimationRespectsReduceMotion() {
        #expect(TempSlider.stateAnimation(Motion.snappy, reduceMotion: false) != nil)
        #expect(TempSlider.stateAnimation(Motion.snappy, reduceMotion: true) == nil)
    }

    @Test func gradientSliderTrackScaleRespectsReduceMotion() {
        for active in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (active ? 1.25 : 1)
                #expect(GradientSlider.trackScaleY(active: active, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func gradientSliderKnobScaleRespectsReduceMotion() {
        for dragging in [false, true] {
            for reduceMotion in [false, true] {
                let expected: CGFloat = reduceMotion ? 1 : (dragging ? 1.08 : 1)
                #expect(GradientSlider.knobScale(dragging: dragging, reduceMotion: reduceMotion) == expected)
            }
        }
    }

    @Test func gradientSliderValueAnimationRespectsReduceMotionAndDragging() {
        for dragging in [false, true] {
            for reduceMotion in [false, true] {
                let animation = GradientSlider.valueAnimation(dragging: dragging, reduceMotion: reduceMotion)
                #expect((animation != nil) == (!dragging && !reduceMotion))
            }
        }
    }

    @Test func gradientSliderStateAnimationRespectsReduceMotion() {
        #expect(GradientSlider.stateAnimation(Motion.snappy, reduceMotion: false) != nil)
        #expect(GradientSlider.stateAnimation(Motion.snappy, reduceMotion: true) == nil)
    }
}
