#if os(macOS)
import SwiftUI

/// What floats over a tab bar on iOS, where there is no tab bar at the bottom: under the content.
@available(macOS 26.0, *)
public extension View {
    func tabViewBottomAccessory(@ViewBuilder content: () -> some View) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0, content: content)
    }

    func tabViewBottomAccessory(isEnabled: Bool, @ViewBuilder content: () -> some View) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if isEnabled {
                content()
            }
        }
    }
}
#endif
