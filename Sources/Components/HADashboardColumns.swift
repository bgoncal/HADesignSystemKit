import SwiftUI

/// How a dashboard view of sections divides the width it is given into columns. The arithmetic of
/// the frontend's `hui-sections-view`, kept apart from the drawing so it can be tested on its own.
public struct HADashboardColumns: Equatable, Sendable {
    /// How many columns of sections fit, capped at what the view allows. This is the number a
    /// `view_columns` visibility condition is checked against.
    public let available: Int
    /// The gap between two columns, and the margin either side of the view.
    public let spacing: CGFloat
    /// What the view is measured with.
    public let metrics: HADashboardColumnMetrics

    /// `--column-min-width`: a column narrower than this is not worth having.
    public static var minimumColumnWidth: CGFloat { HADashboardColumnMetrics().minimumColumnWidth }
    /// `--column-max-width`: a column never grows past this; the view centers instead.
    public static var maximumColumnWidth: CGFloat { HADashboardColumnMetrics().maximumColumnWidth }
    /// `--row-gap`: the space between two rows of sections.
    public static var rowSpacing: CGFloat { HADashboardColumnMetrics().rowSpacing }

    /// Below this width the frontend switches to its narrow gap.
    private static var narrowWidth: CGFloat { 600 }

    /// - Parameters:
    ///   - width: The whole width the view has, margins included.
    ///   - maxColumns: The view's `max_columns`.
    ///   - metrics: What a theme sets, or the frontend's defaults.
    public init(width: CGFloat, maxColumns: Int, metrics: HADashboardColumnMetrics = .init()) {
        let spacing = width <= Self.narrowWidth ? metrics.narrowColumnSpacing : metrics.columnSpacing
        // The margin either side is one gap, so the content is two gaps narrower than the view,
        // and n columns need n - 1 gaps between them.
        let fitting = Int(((width - spacing) / (metrics.minimumColumnWidth + spacing)).rounded(.down))
        self.available = min(max(fitting, 1), max(maxColumns, 1))
        self.spacing = spacing
        self.metrics = metrics
    }

    /// How many columns the view lays out: no more than fit, and no more than its content fills.
    ///
    /// - Parameters:
    ///   - sectionColumns: The widest row its sections would make, the sum of their spans capped
    ///     by ``available``.
    ///   - hasSidebar: Whether the view shows its sidebar, which takes a column of its own.
    public func count(sectionColumns: Int, hasSidebar: Bool) -> Int {
        max(1, min(available, sectionColumns + (hasSidebar ? 1 : 0)))
    }

    /// The most the content of a view with `count` columns grows to before it centers.
    public func maximumContentWidth(count: Int) -> CGFloat {
        CGFloat(count) * metrics.maximumColumnWidth + CGFloat(count - 1) * spacing
    }
}
