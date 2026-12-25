#if !os(watchOS)
import SwiftUI

/// Sizes the dial of an ``HAGauge``: as wide as it is offered and as tall as that makes it, whatever
/// height is offered, unless it has to fit in a card whose height is set from outside.
struct HAGaugeLayout: Layout {
    /// Whether the height offered is the most there is (a dashboard grid's rows).
    let fitsHeight: Bool

    /// The dial is 100 by 55 units.
    private let aspectRatio: CGFloat = 100 / 55
    /// What it is wide when it isn't told, which only happens outside of a card.
    private let idealWidth: CGFloat = 200

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        var width = proposal.width ?? idealWidth
        if fitsHeight, let height = proposal.height {
            width = min(width, height * aspectRatio)
        }
        guard width.isFinite else {
            return CGSize(width: idealWidth, height: idealWidth / aspectRatio)
        }
        return CGSize(width: width, height: width / aspectRatio)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            subview.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
    }
}

#Preview {
    HAGaugeLayout(fitsHeight: false) {
        Color.haPrimary
    }
    .padding()
}
#endif
