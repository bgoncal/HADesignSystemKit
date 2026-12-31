#if !os(watchOS)
import SwiftUI

extension View {
    /// The keyboard and the saved values the system offers for a type of input. A Mac has no keyboard
    /// on the screen to choose.
    func haInputType(_ type: HAInputType) -> some View {
        #if canImport(UIKit)
        keyboardType(type.keyboardType)
            .textContentType(type.textContentType)
        #else
        self
        #endif
    }
}
#endif
