#if !os(watchOS)
import SwiftUI

extension View {
    /// A wheel to turn with a finger, or the menu a Mac has in its place.
    func haWheelPickerStyle() -> some View {
        #if os(macOS)
        pickerStyle(.menu)
        #else
        pickerStyle(.wheel)
        #endif
    }
}
#endif
