#if !os(watchOS)
@testable import HADesignSystemKit
import HAIconicKit
import SwiftUI
import Testing
import UIKit

/// The bitmaps behind the Material Design icons.
@MainActor
struct MaterialDesignIconsImageTests {
    @Test("A glyph is a template of its own, for the menus that ignore SwiftUI's rendering mode")
    func isTemplate() {
        let image = MaterialDesignIconsImage.image(for: .homeIcon, size: 24)

        #expect(image.renderingMode == .alwaysTemplate)
    }

    @Test("A glyph is drawn once for its size")
    func isCached() {
        let first = MaterialDesignIconsImage.image(for: .homeIcon, size: 24)

        #expect(MaterialDesignIconsImage.image(for: .homeIcon, size: 24) === first)
        #expect(MaterialDesignIconsImage.image(for: .homeIcon, size: 20) !== first)
    }

    @Test(
        "A glyph without a size is empty rather than a crash",
        arguments: [0, -4, CGFloat.nan, CGFloat.infinity]
    )
    func hasNoSize(size: CGFloat) {
        #expect(MaterialDesignIconsImage.image(for: .homeIcon, size: size).size == .zero)
    }

    @Test("A card too short for its glyph leaves it out")
    func hasNoRoom() {
        let card = HAButtonCard(name: "Automations", icon: .robotIcon) {}
            .environment(\.haCardFillsHeight, true)
            .frame(width: 200, height: 12)
        let controller = UIHostingController(rootView: card)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        window.rootViewController = controller
        window.isHidden = false
        window.layoutIfNeeded()

        let safeArea = controller.view.safeAreaInsets
        #expect(controller.sizeThatFits(in: window.bounds.size) == CGSize(
            width: 200 + safeArea.left + safeArea.right,
            height: 12 + safeArea.top + safeArea.bottom
        ))
    }
}
#endif
