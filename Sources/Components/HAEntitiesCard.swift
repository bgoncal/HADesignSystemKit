#if !os(watchOS)
import SwiftUI

/// A list of entities on a card, each an ``HAEntityRow``. The SwiftUI counterpart of the frontend's
/// `hui-entities-card`.
///
/// The header can carry a toggle that acts on everything listed — the frontend's `show_header_toggle`
/// — which is why the title is not simply `HACard`'s.
public struct HAEntitiesCard<Content: View>: View {
    private let title: String?
    private let headerToggle: Binding<Bool>?
    private let content: Content

    /// - Parameter headerToggle: Pass a binding to put a toggle beside the title. The caller decides
    ///   what it means for the group, as the frontend leaves that to the card's config.
    public init(
        title: String? = nil,
        headerToggle: Binding<Bool>? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.headerToggle = headerToggle
        self.content = content()
    }

    public var body: some View {
        HACard {
            VStack(spacing: .zero) {
                if title != nil || headerToggle != nil {
                    HStack {
                        if let title {
                            Text(title)
                                .haFont(.cardHeader)
                                .haTextColor(.cardHeader)
                                .lineLimit(1)
                                .accessibilityAddTraits(.isHeader)
                        }
                        Spacer(minLength: DesignSystem.Spaces.one)
                        if let headerToggle {
                            // Named after the card, for VoiceOver: its own label isn't drawn.
                            Toggle("", isOn: headerToggle)
                                .labelsHidden()
                                .toggleStyle(.haEntitySwitch)
                                .accessibilityLabel(optional: title)
                        }
                    }
                    .padding(.top, DesignSystem.Spaces.oneAndHalf)
                }
                VStack(spacing: DesignSystem.Spaces.one) {
                    content
                }
                .padding(.vertical, DesignSystem.Spaces.two)
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEntitiesCard(title: "Living room") {
            HAEntityRow(name: "Paulus", icon: .accountIcon, color: .haSuccessColor, state: "Home")
            HAEntityRow(name: "Humidity", icon: .waterPercentIcon, state: "23.2 %")
            HAEntityRow(name: "Bed Light", icon: .lightbulbIcon, color: .haWarningColor) {
                Toggle("", isOn: .constant(true)).labelsHidden().toggleStyle(.haEntitySwitch)
            }
        }
        HAEntitiesCard(title: "Random group", headerToggle: .constant(true)) {
            HAEntityRow(name: "Romantic Scene", icon: .paletteIcon, actionTitle: "Activate") {}
            HAEntitiesSectionRow(label: "People")
            HAEntityRow(name: "Paulus", icon: .accountIcon, color: .haSuccessColor, state: "Home")
        }
        HAEntitiesCard {
            HAEntitiesSectionRow(label: "No title", isFirst: true)
            HAEntityRow(name: "First under its section", icon: .homeOutlineIcon, state: "On")
        }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAEntitiesCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-entities-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
