#if os(macOS)
import SwiftUI

// Modifiers about what a Mac does not have, a keyboard on the screen and a navigation bar. SwiftUI marks
// them unavailable there; here they do nothing, so a screen is written once.

public enum HAMacKeyboardType {
    case numberPad
    case decimalPad
}

public enum HAMacAutocapitalization {
    case never
    case sentences
}

public enum HAMacTitleDisplayMode {
    case inline
}

public extension View {
    func keyboardType(_: HAMacKeyboardType) -> some View {
        self
    }

    func textInputAutocapitalization(_: HAMacAutocapitalization?) -> some View {
        self
    }

    func navigationBarTitleDisplayMode(_: HAMacTitleDisplayMode) -> some View {
        self
    }
}
#endif
