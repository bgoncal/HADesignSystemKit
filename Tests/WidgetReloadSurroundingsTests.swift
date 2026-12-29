import CoreGraphics
@testable import HADesignSystemKit
import Testing

/// A tap beside the reload control belongs to the rectangles around it, and a tap on the control to
/// none of them: WidgetKit would hand it to the rectangle otherwise.
struct WidgetReloadSurroundingsTests {
    private static let size = CGSize(width: 300, height: 150)

    /// A footer in the middle, a header in a corner, and one the size of the widget.
    @Test(arguments: [
        CGRect(x: 120, y: 130, width: 60, height: 14),
        CGRect(x: 240, y: 0, width: 60, height: 20),
        CGRect(x: 0, y: 0, width: 300, height: 150),
    ])
    func theyCoverEverythingButTheControl(control: CGRect) {
        let rects = WidgetReloadSurroundings.rects(around: [control], in: Self.size)

        #expect(rects.allSatisfy { !$0.insetBy(dx: 0.01, dy: 0.01).intersects(control) })
        let covered = rects.map { $0.width * $0.height }.reduce(0, +)
        #expect(covered == 300 * 150 - control.width * control.height)
    }

    /// The energy widget has one at each end of its header, and what is between them is not a control.
    @Test func whatIsBetweenTwoControlsIsNotAControl() {
        let period = CGRect(x: 10, y: 0, width: 40, height: 20)
        let time = CGRect(x: 100, y: 2, width: 50, height: 14)

        let rects = WidgetReloadSurroundings.rects(around: [period, time], in: Self.size)

        for control in [period, time] {
            #expect(rects.allSatisfy { !$0.insetBy(dx: 0.01, dy: 0.01).intersects(control) })
        }
        let covered = rects.map { $0.width * $0.height }.reduce(0, +)
        let expected: CGFloat = 300 * 150 - 40 * 20 - 50 * 14
        #expect(covered == expected)
        #expect(rects.contains { $0.contains(CGPoint(x: 75, y: 10)) })
    }

    @Test func withoutAControlTheyAreTheWholeWidget() {
        #expect(WidgetReloadSurroundings.rects(around: [], in: Self.size) == [CGRect(origin: .zero, size: Self.size)])
        #expect(WidgetReloadSurroundings.rects(around: [], in: .zero).isEmpty)
    }

    @Test func aControlOutsideTheWidgetTakesNothingAway() {
        let outside = CGRect(x: 0, y: 500, width: 50, height: 20)
        #expect(WidgetReloadSurroundings.rects(around: [outside], in: Self.size) == [CGRect(origin: .zero, size: Self.size)])
    }
}
