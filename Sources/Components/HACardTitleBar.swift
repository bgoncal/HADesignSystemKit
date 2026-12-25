#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The top of a card that is about one entity: its name in the middle, and in the corner the
/// button that opens everything else about it. It goes right to the card's edges and brings its
/// own room with it. The `.title` and `.more-info` of the frontend's
/// `hui-thermostat-card` and `hui-humidifier-card`.
public struct HACardTitleBar: View {
    private let title: String
    private let moreLabel: String
    private let onMore: () -> Void

    private static let height: CGFloat = 48

    /// - Parameter moreLabel: what the button is read out as.
    public init(title: String, moreLabel: String, onMore: @escaping () -> Void) {
        self.title = title
        self.moreLabel = moreLabel
        self.onMore = onMore
    }

    public var body: some View {
        Text(title)
            .haFont(.callout)
            .lineLimit(1)
            // `padding: 8px 30px` around a line of 32: clear of the button, on both sides so that
            // the name stays centred.
            .padding(.horizontal, DesignSystem.Spaces.six)
            .frame(maxWidth: .infinity, minHeight: Self.height)
            .overlay(alignment: .topTrailing) {
                Button(action: onMore) {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                        .haSecondaryText()
                        .frame(width: Self.height, height: Self.height)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(moreLabel)
            }
    }
}

#Preview {
    HACard {
        HACardTitleBar(title: "Living room thermostat", moreLabel: "More information") {}
    }
    .padding()
}

extension HACardTitleBar: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-thermostat-card"
    }

    public static var frontendComponentVersion: String {
        "2026-12-25"
    }
}
#endif
