#if !os(watchOS)
import SwiftUI

/// A picture with a bar across its foot: a title, and icons for the entities of the room it shows.
/// The SwiftUI counterpart of the frontend's `hui-picture-glance-card`.
public struct HAPictureGlanceCard: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight
    @Environment(\.haRadii) private var radii

    private let image: Image
    private let aspectRatio: CGFloat?
    private let title: String?
    private let items: [HAPictureGlanceItem]
    private let toggleItems: [HAPictureGlanceItem]
    private let onTapItem: ((HAPictureGlanceItem) -> Void)?
    private let onHoldItem: ((HAPictureGlanceItem) -> (() -> Void)?)?

    /// `.box { background-color: rgba(0, 0, 0, 0.3) }`: white words stay readable on any picture.
    static let barColor = Color.black.opacity(0.3)
    /// `ha-icon-button { color: #a9a9a9 }`, white once the entity is on.
    private static let inactiveColor = Color(red: 169 / 255, green: 169 / 255, blue: 169 / 255)
    private static let buttonSize: CGFloat = 40
    private static let minHeight: CGFloat = 48

    /// - Parameters:
    ///   - aspectRatio: The picture's, cropping it. `nil` leaves it as it is.
    ///   - items: The entities that are only looked at, in the middle of the bar.
    ///   - toggleItems: The ones that can be switched, at its end.
    ///   - onHoldItem: What holding an item does, `nil` for nothing.
    public init(
        image: Image,
        aspectRatio: CGFloat? = nil,
        title: String? = nil,
        items: [HAPictureGlanceItem],
        toggleItems: [HAPictureGlanceItem] = [],
        onTapItem: ((HAPictureGlanceItem) -> Void)? = nil,
        onHoldItem: ((HAPictureGlanceItem) -> (() -> Void)?)? = nil
    ) {
        self.image = image
        self.aspectRatio = aspectRatio
        self.title = title
        self.items = items
        self.toggleItems = toggleItems
        self.onTapItem = onTapItem
        self.onHoldItem = onHoldItem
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
            cropped
        } else if let aspectRatio {
            HAPictureElementsBox(aspectRatio: aspectRatio) { cropped }
        } else {
            image
                .resizable()
                .scaledToFit()
        }
    }

    private var cropped: some View {
        Color.clear
            .overlay {
                image
                    .resizable()
                    .scaledToFill()
            }
    }

    /// `justify-content: space-between` over the title and the two rows, the empty ones too.
    private var bar: some View {
        HStack(spacing: .zero) {
            if let title {
                Text(title)
                    .haFont(.callout.weight(.medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.leading, DesignSystem.Spaces.one)
                Spacer(minLength: .zero)
            }
            row(items)
            Spacer(minLength: .zero)
            row(toggleItems)
        }
        .padding(.horizontal, DesignSystem.Spaces.one)
        .padding(.vertical, DesignSystem.Spaces.half)
        .frame(maxWidth: .infinity)
        .background(Self.barColor)
    }

    private func row(_ items: [HAPictureGlanceItem]) -> some View {
        HStack(alignment: .top, spacing: .zero) {
            ForEach(items) { button($0) }
        }
        .fixedSize()
    }

    private func button(_ item: HAPictureGlanceItem) -> some View {
        Button {
            onTapItem?(item)
        } label: {
            VStack(spacing: .zero) {
                MaterialDesignIconsImage(icon: item.icon, size: 24)
                    .foregroundStyle(item.isActive ? .white : Self.inactiveColor)
                    .frame(width: Self.buttonSize, height: Self.buttonSize)
                if let state = item.state {
                    Text(state)
                        .haFont(.caption)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(width: Self.buttonSize)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(item.isDisabled)
        .haHoldAction(onHoldItem?(item), isOverButton: true)
        .accessibilityLabel(Text(item.label))
    }
}

#Preview {
    HAPictureGlanceCard(
        image: Image(systemSymbol: .photo),
        aspectRatio: 16 / 9,
        title: "Front garden",
        items: [HAPictureGlanceItem(id: "1", label: "Front door: Closed", icon: .doorIcon)],
        toggleItems: [
            HAPictureGlanceItem(id: "2", label: "Porch light: On", icon: .lightbulbOnIcon, isActive: true),
            HAPictureGlanceItem(id: "3", label: "Garage light: Off", icon: .lightbulbIcon),
        ]
    )
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAPictureGlanceCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-glance-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
