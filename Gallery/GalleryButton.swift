#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// A button of the gallery, drawn in the style it demonstrates. It has no work of its own: a tap only
/// tells the gallery's host which component it was.
///
/// Frontend counterpart: none. Gallery scaffolding, not a component.
struct GalleryButton<Styled: View>: View {
    @Environment(\.onGalleryButtonTap) private var onTap

    private let component: DesignSystemComponent
    private let style: (Button<Text>) -> Styled

    init(_ component: DesignSystemComponent, @ViewBuilder style: @escaping (Button<Text>) -> Styled) {
        self.component = component
        self.style = style
    }

    var body: some View {
        style(Button(component.title) { onTap?(component) })
    }
}

#Preview {
    GalleryButton(.glassButton) { $0.buttonStyle(.glassButton) }
        .padding()
}
#endif
