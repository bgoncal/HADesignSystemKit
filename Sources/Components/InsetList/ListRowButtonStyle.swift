#if os(macOS)
import SwiftUI

/// A button that is a whole row of a list: its label as it is, pressed anywhere along the row. The Mac would
/// otherwise draw the row as a push button with a bezel.
struct ListRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

#Preview {
    List {
        Button {} label: {
            Text(verbatim: "Row")
        }
        .listRowButton()
    }
}
#endif
