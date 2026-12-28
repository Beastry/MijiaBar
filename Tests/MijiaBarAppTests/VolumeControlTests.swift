import Testing
import MijiaCore
@testable import MijiaBarApp

@Suite(.serialized) struct VolumeControlTests {
    private func with(_ lang: AppLang, _ body: () -> Void) {
        let old = currentLang
        currentLang = lang
        defer { currentLang = old }
        body()
    }

    @Test func steppedValueClampsToRange() {
        #expect(VolumeControl.steppedValue(from: 50, delta: 5, in: 0...100) == 55)
        #expect(VolumeControl.steppedValue(from: 50, delta: -5, in: 0...100) == 45)
        #expect(VolumeControl.steppedValue(from: 0, delta: -5, in: 0...100) == 0)
        #expect(VolumeControl.steppedValue(from: 100, delta: 5, in: 0...100) == 100)
    }

    @Test func stepLabelLocalizesNegativeAndPositiveDeltas() {
        for (lang, expectedDecrease, expectedIncrease) in [
            (AppLang.zhHans, "降低音量", "提高音量"),
            (.en, "Decrease volume", "Increase volume"),
            (.zhHant, "降低音量", "提高音量")
        ] {
            with(lang) {
                let decrease = VolumeControl.stepLabel(for: -5)
                let increase = VolumeControl.stepLabel(for: 5)
                #expect(!decrease.isEmpty && decrease == expectedDecrease)
                #expect(!increase.isEmpty && increase == expectedIncrease)
                #expect(decrease != increase)
            }
        }
    }
}
