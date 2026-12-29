#if !os(watchOS)
import SwiftUI

/// The part of a widget that is not a reload control, as rectangles above, below and beside each one.
///
/// Rectangles, because WidgetKit picks a tap's owner from the frames it archived: one view behind
/// everything would take the taps meant for the reload control as well.
enum WidgetReloadSurroundings {
    /// - Parameters:
    ///   - controls: The frames of the reload controls. What is between two of them is not a control.
    ///   - size: The size of the widget.
    static func rects(around controls: [CGRect], in size: CGSize) -> [CGRect] {
        let widget = CGRect(origin: .zero, size: size)
        guard !widget.isEmpty else { return [] }
        return controls.reduce([widget]) { rects, control in
            rects.flatMap { subtract(control, from: $0) }
        }
    }

    private static func subtract(_ control: CGRect, from rect: CGRect) -> [CGRect] {
        let hole = control.intersection(rect)
        guard !hole.isEmpty else { return [rect] }
        return [
            CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: hole.minY - rect.minY),
            CGRect(x: rect.minX, y: hole.maxY, width: rect.width, height: rect.maxY - hole.maxY),
            CGRect(x: rect.minX, y: hole.minY, width: hole.minX - rect.minX, height: hole.height),
            CGRect(x: hole.maxX, y: hole.minY, width: rect.maxX - hole.maxX, height: hole.height),
        ].filter { $0.width > 0 && $0.height > 0 }
    }
}
#endif
