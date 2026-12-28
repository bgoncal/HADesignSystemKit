@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// A slider takes the drags along its track and leaves the others to the page it is on.
@MainActor
struct HASliderTouchesTests {
    /// A pan as far as it was dragged, wherever it is asked.
    private final class DraggedPan: UIPanGestureRecognizer {
        var dragged = CGPoint.zero
        var reached = UIGestureRecognizer.State.possible
        override var state: UIGestureRecognizer.State {
            get { reached }
            set { reached = newValue }
        }

        override func translation(in view: UIView?) -> CGPoint { dragged }
        override func location(in view: UIView?) -> CGPoint { dragged }
    }

    private func coordinator(
        vertical: Bool = false,
        isDisabled: Bool = false,
        told: @escaping (String) -> Void = { _ in }
    ) -> HASliderTouches.Coordinator {
        HASliderTouches.Coordinator(HASliderTouches(
            vertical: vertical,
            isDisabled: isDisabled,
            onMove: { told("move \(Int($0.x))") },
            onRelease: { told("release \(Int($0.x))") },
            onCancel: { told("cancel") }
        ))
    }

    @Test(arguments: [
        (CGPoint(x: 12, y: 3), false, true),
        (CGPoint(x: -12, y: 3), false, true),
        (CGPoint(x: 3, y: 12), false, false),
        (CGPoint(x: 3, y: -12), false, false),
        (CGPoint(x: 3, y: -12), true, true),
        (CGPoint(x: 12, y: 3), true, false),
        // Neither way: the page has it.
        (CGPoint(x: 8, y: 8), false, false),
    ])
    func onlyADragAlongTheTrackIsTheSliders(dragged: CGPoint, vertical: Bool, begins: Bool) {
        let pan = DraggedPan()
        pan.dragged = dragged
        #expect(coordinator(vertical: vertical).gestureRecognizerShouldBegin(pan) == begins)
    }

    @Test func aDisabledSliderTakesNothing() {
        let pan = DraggedPan()
        pan.dragged = CGPoint(x: 12, y: 0)
        #expect(!coordinator(isDisabled: true).gestureRecognizerShouldBegin(pan))
        #expect(!coordinator(isDisabled: true).gestureRecognizerShouldBegin(UITapGestureRecognizer()))
        #expect(coordinator().gestureRecognizerShouldBegin(UITapGestureRecognizer()))
    }

    @Test func aDragIsFollowedUntilItIsLetGoOrTakenAway() {
        var told: [String] = []
        let coordinator = coordinator { told.append($0) }
        let pan = DraggedPan()
        for (state, x) in [(UIGestureRecognizer.State.began, 10), (.changed, 20), (.ended, 30), (.cancelled, 40)] {
            pan.reached = state
            pan.dragged = CGPoint(x: x, y: 0)
            coordinator.pan(pan)
        }
        #expect(told == ["move 10", "move 20", "release 30", "cancel"])
    }
}
