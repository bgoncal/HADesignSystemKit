#if !os(watchOS)
import SwiftUI

public extension View {
    /// Marks a value the next entry may change. While the widget reloads it is a pulsing
    /// placeholder; while a control in the widget runs, the value itself pulses.
    ///
    /// Apply it to the value, never to the whole label of an intent's button: with
    /// `invalidatableContent()` there, a tap opens the app and the intent never runs.
    func widgetReloadingValue() -> some View {
        modifier(WidgetReloadingValueModifier())
    }

    /// Rolls a state to what it now says, figure by figure, instead of swapping it, the way
    /// ``HATileInfo`` does.
    func widgetRollingText(_ text: String) -> some View {
        modifier(WidgetRollingTextModifier(text: text))
    }

    /// Marks the control that reloads the widget, so `widgetReloadSurroundings(_:)` leaves it alone.
    func widgetReloadControl() -> some View {
        anchorPreference(key: WidgetReloadControlBoundsKey.self, value: .bounds) { [$0] }
    }

    /// Puts `filler` behind everything but the reload control: what a tap beside the control and the
    /// widget's other controls does.
    func widgetReloadSurroundings(@ViewBuilder _ filler: @escaping () -> some View) -> some View {
        backgroundPreferenceValue(WidgetReloadControlBoundsKey.self) { anchors in
            GeometryReader { proxy in
                let rects = WidgetReloadSurroundings.rects(around: anchors.map { proxy[$0] }, in: proxy.size)
                ForEach(Array(rects.enumerated()), id: \.offset) { _, rect in
                    filler()
                        .frame(width: rect.width, height: rect.height)
                        .offset(x: rect.minX, y: rect.minY)
                }
            }
        }
    }
}
#endif
