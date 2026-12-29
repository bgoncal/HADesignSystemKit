#if !os(watchOS)
import SwiftUI

/// The part of a widget that is not its reload control, as the rectangles above, below and beside it.
///
/// Rectangles, because WidgetKit picks a tap's owner from the frames it archived: one view behind
/// everything would take the taps meant for the reload control as well.
enum WidgetReloadSurroundings {
    /// - Parameters:
    ///   - controls: The frames of the reload controls. Several of them are left out as one.
    ///   - size: The size of the widget.
    static func rects(around controls: [CGRect], in size: CGSize) -> [CGRect] {
        let bounds = CGRect(origin: .zero, size: size)
        guard let first = controls.first else { return bounds.isEmpty ? [] : [bounds] }
        let hole = controls.dropFirst().reduce(first) { $0.union($1) }.intersection(bounds)
        guard !hole.isNull else { return [bounds] }
        return [
            CGRect(x: 0, y: 0, width: bounds.width, height: hole.minY),
            CGRect(x: 0, y: hole.maxY, width: bounds.width, height: bounds.maxY - hole.maxY),
            CGRect(x: 0, y: hole.minY, width: hole.minX, height: hole.height),
            CGRect(x: hole.maxX, y: hole.minY, width: bounds.maxX - hole.maxX, height: hole.height),
        ].filter { $0.width > 0 && $0.height > 0 }
    }
}
#endif
