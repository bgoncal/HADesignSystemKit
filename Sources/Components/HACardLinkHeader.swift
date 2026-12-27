#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A card's title with, at the end of its line, an arrow to the page the card is a part of: the
/// `.card-header` of the frontend's history graph and logbook cards.
struct HACardLinkHeader: View {
    let title: String
    let linkLabel: String?
    let onOpenLink: (() -> Void)?

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Text(title)
                .haFont(.cardHeader)
                .haTextColor(.cardHeader)
                .haTextStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if let onOpenLink {
                Button(action: onOpenLink) {
                    MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                        .haTextStyle(.primary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(linkLabel ?? title))
                // The touch target reaches past the icon without moving it.
                .padding(.trailing, -10)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, DesignSystem.Spaces.oneAndHalf)
        .frame(minHeight: 48)
    }
}

#Preview {
    HACard {
        HACardLinkHeader(title: "Logbook", linkLabel: "Activity") {}
    }
    .padding()
}
#endif
