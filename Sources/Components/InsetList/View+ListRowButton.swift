#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a button that is a row of a `List` as the row it is on a Mac too. iOS does so by itself. On a
    /// list it applies to every button in it.
    @ViewBuilder
    func listRowButton() -> some View {
        #if os(macOS)
        buttonStyle(ListRowButtonStyle())
        #else
        self
        #endif
    }
}
#endif
