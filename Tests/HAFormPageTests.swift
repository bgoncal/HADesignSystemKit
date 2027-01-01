#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// What a form page is made of in each look, and what it tells its fields.
@MainActor
struct HAFormPageTests {
    private final class Found {
        var style: HAComponentStyle?
    }

    /// Notes the look the fields of the page are to be drawn in.
    private struct Probe: View {
        @Environment(\.haComponentStyle) private var style
        let found: Found

        var body: some View {
            found.style = style
            return HAInput(label: "Name", text: .constant("Kitchen"))
        }
    }

    private func page(in style: HAComponentStyle) -> (style: HAComponentStyle?, hasList: Bool, ground: UIColor?) {
        let found = Found()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        window.rootViewController = UIHostingController(rootView: HAFormPage { Probe(found: found) }
            .haComponentStyle(style)
            .environment(\.colorScheme, .light))
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
        defer { window.isHidden = true }
        let list = Self.views(in: window).compactMap { $0 as? UICollectionView }.first
        return (found.style, list != nil, list?.backgroundColor?.resolvedColor(with: window.traitCollection))
    }

    private static func views(in view: UIView) -> [UIView] {
        view.subviews.flatMap { [$0] + views(in: $0) }
    }

    /// White fields on the system's gray page, and not gray ones on a white page.
    @Test func inTheSystemsLookTheFieldsAreRowsOfAGroupedList() {
        let page = page(in: .platform)
        #expect(page.style == .platformRow)
        #expect(page.hasList)
        let gray = UIColor.systemGroupedBackground.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        #expect(page.ground == gray)
    }

    /// A page laid out by hand tells its fields what they stand on.
    @Test(arguments: [
        (HAComponentStyle.platform, false, HAComponentStyle.platformCard),
        (.platform, true, .platform),
        (.platformRow, false, .platformCard),
        (.frontend, false, .frontend),
    ])
    func theFieldsOfAPageLaidOutByHandStandOutFromIt(
        style: HAComponentStyle,
        areOnCards: Bool,
        expected: HAComponentStyle
    ) {
        let found = Found()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        window.rootViewController = UIHostingController(rootView: Probe(found: found)
            .haFormGround(fieldsAreOnCards: areOnCards)
            .haComponentStyle(style))
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        #expect(found.style == expected)
        window.isHidden = true
    }

    @Test func inTheFrontendsLookItIsAColumnOfItsFields() {
        let page = page(in: .frontend)
        #expect(page.style == .frontend)
        #expect(!page.hasList)
    }
}
#endif
