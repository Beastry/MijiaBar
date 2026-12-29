import Testing
@testable import MijiaBarApp
@testable import MijiaCore

@Suite(.serialized) @MainActor struct IconButtonTests {
    @Test(arguments: [
        (AppLang.zhHans, "已开启", "已关闭", "已收藏", "未收藏"),
        (.en, "On", "Off", "Favorited", "Not favorited"),
        (.zhHant, "已開啟", "已關閉", "已收藏", "未收藏"),
    ])
    func localizedAccessibilityValues(lang: AppLang, on: String, off: String, favorited: String, notFavorited: String) {
        let old = currentLang; currentLang = lang; defer { currentLang = old }
        #expect(IconButton.toggleAccessibilityValue(true) == on)
        #expect(IconButton.toggleAccessibilityValue(false) == off)
        #expect(IconButton.favoriteAccessibilityValue(true) == favorited)
        #expect(IconButton.favoriteAccessibilityValue(false) == notFavorited)
    }

    @Test func accessibilityValueIsOptional() {
        let back = IconButton(icon: "chevron.left", help: "Back") {}
        let reorder = IconButton(icon: "arrow.up.arrow.down", help: "Reorder", a11yValue: "On") {}
        #expect(back.a11yValue == nil)
        #expect(reorder.a11yValue == "On")
    }
}
