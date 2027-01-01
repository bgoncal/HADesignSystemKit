#if !os(watchOS)
import SwiftUI

public extension View {
    /// Draws a page of fields that is laid out by hand, and not in an ``HAFormPage``, on the ground the
    /// system's look (``HAComponentStyle``) has its forms on: the gray page of an inset grouped list, with
    /// each field on a white card of its own. In the frontend's look it changes nothing.
    ///
    /// - Parameter fieldsAreOnCards: Whether the page draws cards its fields are in. The cards are then
    ///   what is white, and the fields keep the fill that tells them apart from a card.
    func haFormGround(fieldsAreOnCards: Bool = false) -> some View {
        modifier(HAFormGroundModifier(fieldsAreOnCards: fieldsAreOnCards))
    }
}

private struct HAFormGroundModifier: ViewModifier {
    @Environment(\.haComponentStyle) private var style
    let fieldsAreOnCards: Bool

    func body(content: Content) -> some View {
        if style.isPlatform {
            content
                .haComponentStyle(fieldsAreOnCards ? .platform : .platformCard)
                .haInsetListPage()
        } else {
            content
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.two) {
            HAInput(label: "Name", text: .constant("Kitchen"))
            HASwitchField(label: "Use SSL", isOn: .constant(true))
        }
        .padding()
    }
    .haFormGround()
    .haComponentStyle(.platform)
}
#endif
