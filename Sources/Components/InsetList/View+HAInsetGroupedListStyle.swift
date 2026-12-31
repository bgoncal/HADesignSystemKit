#if !os(watchOS)
import SwiftUI

extension View {
    /// The system's inset grouped list, or the nearest a Mac has to it.
    func haInsetGroupedListStyle() -> some View {
        #if os(macOS)
        listStyle(.inset)
        #else
        listStyle(.insetGrouped)
        #endif
    }
}
#endif
