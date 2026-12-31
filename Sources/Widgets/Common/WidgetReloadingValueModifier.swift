#if !os(watchOS)
import SwiftUI

/// See `widgetReloadingValue()`.
struct WidgetReloadingValueModifier: ViewModifier {
    @Environment(\.widgetIsReloading) private var isReloading

    /// Close to the system's own placeholder, on a light and on a dark card.
    private static let placeholderOpacity = 0.15
    /// Too little to be seen, and not nothing: SwiftUI doesn't roll a text it isn't drawing, so the
    /// value would swap instead of rolling to the next one.
    private static let hiddenOpacity = 0.002

    func body(content: Content) -> some View {
        // Both are always there, one of them transparent: the value keeps its identity, so it can
        // roll to the next one, and the placeholder keeps the value's size.
        let value = content
            .opacity(isReloading ? Self.hiddenOpacity : 1)
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half)
                    .fill(Color.primary.opacity(Self.placeholderOpacity))
                    // A line of text is taller than its letters.
                    .padding(.vertical, 1)
                    .opacity(isReloading ? 1 : 0)
                    .accessibilityHidden(true)
            }
        if #available(iOS 17, macOS 14, tvOS 17, visionOS 1, *) {
            value.invalidatableContent()
        } else {
            value
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
        Text(verbatim: "21.4 °C").widgetReloadingValue()
        Text(verbatim: "21.4 °C").widgetReloadingValue().environment(\.widgetIsReloading, true)
    }
    .padding()
}
#endif
