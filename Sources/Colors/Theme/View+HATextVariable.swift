#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a text in the theme's own colour for that kind of text. Without one it is left as it
    /// is, so this goes before ``haTextStyle(_:unless:)``.
    func haTextColor(_ variable: HATextVariable) -> some View {
        modifier(HATextVariableModifier(variable: variable))
    }
}

private struct HATextVariableModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    let variable: HATextVariable

    func body(content: Content) -> some View {
        let theme = palette ?? HAThemeStore.current
        if let color = theme?.ownColor(variable.rawValue, isDark: colorScheme == .dark) {
            content.foregroundStyle(Color(color))
        } else {
            content
        }
    }
}
#endif
