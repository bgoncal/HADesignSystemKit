#if os(macOS)
import SwiftUI

/// Stands in for iOS's `EditButton`: switches the edit mode a screen put in its environment.
public struct EditButton: View {
    @Environment(\.editMode) private var editMode

    public init() {}

    public var body: some View {
        if let editMode {
            Toggle(isOn: Binding(
                get: { editMode.wrappedValue.isEditing },
                set: { editMode.wrappedValue = $0 ? .active : .inactive }
            )) {
                Image(systemName: "pencil")
            }
            .toggleStyle(.button)
        }
    }
}
#endif
