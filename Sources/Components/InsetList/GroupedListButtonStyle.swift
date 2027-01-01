#if os(macOS)
import SwiftUI

/// A button that is the action of a row in a `GroupedList`: plain text in the tint colour, or in red when it
/// destroys something, the way a list draws it on iOS. The Mac's own borderless style draws it in grey.
struct GroupedListButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(configuration.role == .destructive ? AnyShapeStyle(.red) : AnyShapeStyle(.tint))
            .opacity(isEnabled ? (configuration.isPressed ? 0.5 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

#Preview {
    Form {
        Button {} label: {
            Text(verbatim: "Action")
        }
        Button(role: .destructive) {} label: {
            Text(verbatim: "Delete")
        }
        Button {} label: {
            Text(verbatim: "Unavailable")
        }
        .disabled(true)
    }
    .formStyle(.grouped)
    .buttonStyle(GroupedListButtonStyle())
}
#endif
