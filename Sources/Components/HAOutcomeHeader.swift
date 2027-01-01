#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// How something the user went through ended, at the head of its last page: the icon of what it was about,
/// on a tile with a badge that says whether it worked, what happened, and a word more about it.
///
/// It is as tall as what it says. A page with nothing else on it centers it, and one that has more to offer
/// starts with it.
public struct HAOutcomeHeader<Icon: View, Detail: View>: View {
    @Environment(\.haComponentStyle) private var style
    private let heading: String
    private let outcome: HAOutcome
    private let icon: Icon
    private let detail: Detail

    /// - Parameters:
    ///   - heading: What happened, in a few words.
    ///   - icon: The icon of what it was about, drawn 60 points wide and high.
    ///   - detail: What else there is to say about it.
    public init(
        _ heading: String,
        outcome: HAOutcome = .success,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder detail: () -> Detail
    ) {
        self.heading = heading
        self.outcome = outcome
        self.icon = icon()
        self.detail = detail()
    }

    private let tileSize: CGFloat = 96
    private let iconSize: CGFloat = 60
    private let badgeSize: CGFloat = 32
    private let badgeGap: CGFloat = 3
    /// How far the badge reaches out of the tile's corner.
    private let badgeReach: CGFloat = 10

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            tile
                .accessibilityHidden(true)
                .padding(.bottom, DesignSystem.Spaces.two)
            Text(heading)
                .haFont(.title2.bold())
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            detail
                .haFont(.body)
                .fixedSize(horizontal: false, vertical: true)
                .haSecondaryText()
        }
        .multilineTextAlignment(.center)
        // As wide as an empty state's words, so that long ones stay readable.
        .frame(maxWidth: 500)
        .frame(maxWidth: .infinity)
    }

    private var tile: some View {
        icon
            .frame(width: iconSize, height: iconSize)
            .frame(width: tileSize, height: tileSize)
            .background(tileFill)
            .clipShape(HAOutcomeTileShape(
                cornerRadius: DesignSystem.CornerRadius.three,
                notch: notch
            ))
            .overlay(alignment: .bottomTrailing) {
                Image(systemSymbol: outcome.symbol)
                    .resizable()
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, outcome.color)
                    .frame(width: badgeSize, height: badgeSize)
                    .padding([.bottom, .trailing], -badgeReach)
            }
    }

    /// The badge's place with the gap around it, from the tile's corner.
    private var notch: CGRect {
        let origin = tileSize + badgeReach - badgeSize - badgeGap
        let side = badgeSize + 2 * badgeGap
        return CGRect(x: origin, y: origin, width: side, height: side)
    }

    /// White on the gray page the system's forms are on.
    private var tileFill: AnyShapeStyle {
        style.isPlatform ? AnyShapeStyle(HAInsetListFill.card) : AnyShapeStyle(Color.haSecondaryBackground)
    }
}

public extension HAOutcomeHeader where Detail == EmptyView {
    /// An outcome its heading says all about.
    init(_ heading: String, outcome: HAOutcome = .success, @ViewBuilder icon: () -> Icon) {
        self.init(heading, outcome: outcome, icon: icon, detail: { EmptyView() })
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.six) {
        HAOutcomeHeader("The issue is repaired!") {
            MaterialDesignIconsImage(icon: .toolsIcon, size: 60)
        } detail: {
            Text(verbatim: "Command Line")
        }
        HAOutcomeHeader("Aborted", outcome: .stopped) {
            MaterialDesignIconsImage(icon: .lightbulbIcon, size: 60)
        } detail: {
            Text(verbatim: "The bridge is already configured.")
        }
    }
    .padding()
}
#endif
