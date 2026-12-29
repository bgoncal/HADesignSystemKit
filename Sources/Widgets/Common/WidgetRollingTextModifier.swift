#if !os(watchOS)
import SwiftUI

/// See `widgetRollingText(_:)`.
struct WidgetRollingTextModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    let text: String

    func body(content: Content) -> some View {
        content
            .contentTransition(.numericText())
            .animation(HAStateTransition.animation(reducesMotion: reducesMotion), value: text)
    }
}

#Preview {
    WidgetRollingTextPreview()
}

/// Taps change the state, to see it roll.
private struct WidgetRollingTextPreview: View {
    @State private var value = 21

    var body: some View {
        Button("\(value).5 °C") { value += 7 }
            .widgetRollingText("\(value)")
            .padding()
    }
}
#endif
