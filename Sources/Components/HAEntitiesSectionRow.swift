#if !os(watchOS)
import SwiftUI

/// The row that starts a group in an ``HAEntitiesCard``: a rule from one side of the card to the
/// other, and the group's name under it where it has one. The frontend's `hui-section-row`.
public struct HAEntitiesSectionRow: View {
    private let label: String?
    private let isFirst: Bool

    /// - Parameter isFirst: The row that starts a card with no title has no rule over it.
    public init(label: String? = nil, isFirst: Bool = false) {
        self.label = label
        self.isFirst = isFirst
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            if !isFirst {
                Rectangle()
                    .fill(Color.haDivider)
                    .frame(height: 1)
                    // Over the card's own padding, to its sides.
                    .padding(.horizontal, -DesignSystem.Spaces.two)
                    .padding(.top, DesignSystem.Spaces.one)
                    .accessibilityHidden(true)
            }
            if let label, !label.isEmpty {
                Text(label)
                    .haFont(.subheadline.weight(.medium))
                    .padding(.leading, DesignSystem.Spaces.one)
                    .padding(.top, isFirst ? .zero : DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HAEntitiesCard(title: "House") {
        HAEntityRow(name: "Door", icon: .doorIcon, state: "Closed")
        HAEntitiesSectionRow(label: "Upstairs")
        HAEntityRow(name: "Window", icon: .windowClosedIcon, state: "Closed")
        HAEntitiesSectionRow()
        HAEntityRow(name: "Roof", icon: .homeRoofIcon, state: "Closed")
    }
    .padding()
}

extension HAEntitiesSectionRow: FrontendComponent {
    public static var frontendComponentName: String { "hui-section-row" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
