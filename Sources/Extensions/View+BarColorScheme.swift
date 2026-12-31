#if !os(watchOS)
import SwiftUI

extension View {
    /// Light or dark for the title and buttons of the system's bar over a page: the navigation bar, or
    /// the window's toolbar on a Mac.
    func haBarColorScheme(_ colorScheme: ColorScheme?) -> some View {
        #if os(macOS)
        toolbarColorScheme(colorScheme, for: .windowToolbar)
        #else
        toolbarColorScheme(colorScheme, for: .navigationBar)
        #endif
    }
}
#endif
