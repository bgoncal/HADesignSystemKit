#if os(macOS)
import SwiftUI

/// Stands in for iOS's `EditMode`. A Mac list is reordered at any time, so the mode only says what a
/// screen draws beside its rows, such as the buttons that remove them.
public enum EditMode: Sendable {
    case inactive
    case transient
    case active

    public var isEditing: Bool {
        self != .inactive
    }
}
#endif
