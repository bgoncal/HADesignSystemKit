#if !os(watchOS)
import SwiftUI

public extension View {
    /// The footer of a section in a `GroupedList` with editable rows. The list under it on a Mac draws a
    /// footer like a header, in bold and cut off at one line; this shows all of it, as iOS does.
    @ViewBuilder
    func groupedListFooter() -> some View {
        #if os(macOS)
        lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .font(.footnote)
            .fontWeight(.regular)
        #else
        self
        #endif
    }
}
#endif
