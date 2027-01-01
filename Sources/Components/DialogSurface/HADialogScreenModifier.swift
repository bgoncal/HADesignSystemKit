#if !os(watchOS)
import SwiftUI

/// See ``SwiftUICore/View/haDialogSurface()``.
struct HADialogScreenModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let surface = HADialogSurface(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
        #if os(macOS)
        opaque(content, on: surface)
        #else
        if #available(iOS 18.0, macCatalyst 18.0, macOS 15.0, *), surface.isSeeThrough {
            // The sheet draws the surface, once for all its screens.
            content.containerBackground(.clear, for: .navigation)
        } else {
            opaque(content, on: surface)
        }
        #endif
    }

    private func opaque(_ content: Content, on surface: HADialogSurface) -> some View {
        content.background {
            ZStack {
                // Before iOS 18, and on a Mac, a screen of a stack cannot be seen through: the surface
                // is laid over the card's colour.
                if surface.isSeeThrough {
                    Color.haCardBackground.ignoresSafeArea()
                }
                (surface.color.map { Color($0) } ?? .haCardBackground).ignoresSafeArea()
            }
        }
    }
}
#endif
