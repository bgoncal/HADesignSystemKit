#if os(macOS)
import SwiftUI

/// A menu in a row of a `GroupedList`. It is drawn as a button, so it would otherwise take
/// `GroupedListButtonStyle` and lose the arrow that tells it opens.
struct GroupedListMenuStyle: MenuStyle {
    func makeBody(configuration: Configuration) -> some View {
        Menu(configuration)
            .menuStyle(.button)
            .buttonStyle(.borderless)
    }
}

#Preview {
    Form {
        LabeledContent {
            Menu {
                Button {} label: {
                    Text(verbatim: "Choice")
                }
            } label: {
                Text(verbatim: "Default")
            }
        } label: {
            Text(verbatim: "Setting")
        }
    }
    .formStyle(.grouped)
    .menuStyle(GroupedListMenuStyle())
}
#endif
