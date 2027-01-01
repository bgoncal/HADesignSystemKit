#if os(macOS)
import SwiftUI

private struct EditModeKey: EnvironmentKey {
    static let defaultValue: Binding<EditMode>? = nil
}

public extension EnvironmentValues {
    /// The edit mode a screen put in its environment, as on iOS.
    var editMode: Binding<EditMode>? {
        get { self[EditModeKey.self] }
        set { self[EditModeKey.self] = newValue }
    }
}
#endif
