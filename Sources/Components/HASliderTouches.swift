#if canImport(UIKit) && !os(watchOS)
import SwiftUI
import UIKit

/// The touches of a slider, laid over its track: a tap, and a drag along it. A drag across it is
/// left to the page behind, which scrolls, as the frontend's `touch-action` leaves it.
///
/// A `DragGesture` cannot leave a drag to anybody: from the first touch it is the slider's, whichever
/// way the finger goes on.
struct HASliderTouches: UIViewRepresentable {
    /// Whether the slider goes up and down.
    var vertical = false
    var isDisabled = false
    /// Where the finger is, in the track's coordinates, as it moves.
    let onMove: (CGPoint) -> Void
    /// Where the finger let go, or tapped.
    let onRelease: (CGPoint) -> Void
    /// The drag was taken away, by a call for one: the slider goes back to where it was.
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pan))
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        view.addGestureRecognizer(pan)
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap))
        tap.delegate = context.coordinator
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        context.coordinator.touches = self
    }

    /// Whether a drag that starts in a direction is the slider's.
    static func takes(_ translation: CGPoint, vertical: Bool) -> Bool {
        vertical ? abs(translation.y) > abs(translation.x) : abs(translation.x) > abs(translation.y)
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var touches: HASliderTouches

        init(_ touches: HASliderTouches) {
            self.touches = touches
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard !touches.isDisabled else {
                return false
            }
            guard let pan = recognizer as? UIPanGestureRecognizer else {
                return true
            }
            return HASliderTouches.takes(pan.translation(in: pan.view), vertical: touches.vertical)
        }

        @objc func pan(_ recognizer: UIPanGestureRecognizer) {
            let location = recognizer.location(in: recognizer.view)
            switch recognizer.state {
            case .began, .changed: touches.onMove(location)
            case .ended: touches.onRelease(location)
            case .cancelled, .failed: touches.onCancel()
            default: break
            }
        }

        @objc func tap(_ recognizer: UITapGestureRecognizer) {
            touches.onRelease(recognizer.location(in: recognizer.view))
        }
    }
}

#Preview {
    ScrollView {
        Color.haPrimary
            .frame(height: 40)
            .overlay {
                HASliderTouches(onMove: { _ in }, onRelease: { _ in }, onCancel: {})
            }
            .padding()
    }
}
#endif
