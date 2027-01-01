#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

@MainActor
struct HADateRangeNavTests {
    private static let short = "Dec 18, 6:00 PM – Dec 18, 9:00 PM"
    private static let withYears = "Dec 31, 2026, 10:00 PM – Jan 1, 2027, 12:00 AM"

    private func size(_ label: String, in width: CGFloat) -> CGSize {
        let nav = HADateRangeNav(label: label, onPrevious: {}, onNext: {}, onPick: {})
        return UIHostingController(rootView: nav)
            .sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
    }

    @Test func aRangeThatFitsIsOnOneLineAndNoWiderThanItsLabel() {
        let size = size(Self.short, in: 1000)
        #expect(size.height == 32)
        #expect(size.width < 400)
    }

    /// The label of a range in another year says the year twice: on a phone it pushed the page off the screen.
    @Test(arguments: [288, 343, 370] as [CGFloat])
    func aRangeWithYearsStaysWithinAPhone(width: CGFloat) {
        let size = size(Self.withYears, in: width)
        #expect(size.width <= width)
        #expect(size.height > 32)
    }

    @Test func theEndGoesUnderTheStart() {
        #expect(HADateRangeNav.brokenLabel(Self.short) == "Dec 18, 6:00 PM –\nDec 18, 9:00 PM")
        #expect(HADateRangeNav.brokenLabel("Today") == "Today")
    }
}
#endif
