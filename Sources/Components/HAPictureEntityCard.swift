#if !os(watchOS)
import SwiftUI

/// An entity drawn as a picture, in practice a camera's still, with what it is called and the state
/// it is in on a bar across its foot. The frontend's `hui-picture-entity-card`.
///
/// In a grid that gives a card its height the picture fills it and is cropped to it; anywhere else
/// the card is as tall as the picture is at the card's width.
public struct HAPictureEntityCard: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight
    @Environment(\.haRadii) private var radii

    private let image: Image
    private let name: String?
    private let state: String?

    /// `ha-card { min-height: 75px }`.
    private static let minHeight: CGFloat = 75

    /// - Parameters:
    ///   - name: At the start of the bar, or in its middle when there is no state. With neither
    ///     the picture is bare.
    ///   - state: At the end of the bar, or in its middle when there is no name.
    public init(image: Image, name: String? = nil, state: String? = nil) {
        self.image = image
        self.name = name
        self.state = state
    }

    public var body: some View {
        picture
            .frame(maxWidth: .infinity, minHeight: Self.minHeight)
            // As tall as the picture is at the card's width, whatever height is offered: a frame with
            // only a smallest height gives in down to it.
            .fixedSize(horizontal: false, vertical: !fillsHeight)
            .overlay(alignment: .bottom) { bar }
            .clipShape(RoundedRectangle(cornerRadius: radii.card))
    }

    @ViewBuilder private var picture: some View {
        if fillsHeight {
            // The frame comes from outside; the picture fills it and is cropped to it.
            Color.clear
                .overlay {
                    image
                        .resizable()
                        .scaledToFill()
                }
        } else {
            image
                .resizable()
                .scaledToFit()
        }
    }

    @ViewBuilder private var bar: some View {
        if name != nil || state != nil {
            HStack(spacing: DesignSystem.Spaces.one) {
                if let name {
                    Text(name)
                }
                if name != nil, state != nil {
                    Spacer(minLength: .zero)
                }
                if let state {
                    Text(state)
                }
            }
            .haFont(.callout)
            .lineLimit(1)
            .foregroundStyle(.white)
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
            .background(HAPictureGlanceCard.barColor)
        }
    }
}

#Preview {
    HAPictureEntityCard(image: Image(systemSymbol: .photo), name: "Front door", state: "Idle")
        .padding()
}

extension HAPictureEntityCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-entity-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
