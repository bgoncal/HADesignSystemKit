import CoreGraphics
import Foundation

/// The measures a dashboard view of sections is laid out with: the frontend's defaults, or what a
/// theme sets for its `--ha-view-sections-*` variables.
public struct HADashboardColumnMetrics: Equatable, Sendable {
    /// The gap between two columns, and the margin either side of the view.
    public var columnSpacing: CGFloat
    /// The same gap in a narrow view.
    public var narrowColumnSpacing: CGFloat
    /// The space between two rows of sections.
    public var rowSpacing: CGFloat
    /// A column narrower than this is not worth having.
    public var minimumColumnWidth: CGFloat
    /// A column never grows past this; the view centers instead.
    public var maximumColumnWidth: CGFloat

    public init(
        columnSpacing: CGFloat = DesignSystem.Spaces.four,
        narrowColumnSpacing: CGFloat = DesignSystem.Spaces.one,
        rowSpacing: CGFloat = DesignSystem.Spaces.three,
        minimumColumnWidth: CGFloat = 320,
        maximumColumnWidth: CGFloat = 500
    ) {
        self.columnSpacing = columnSpacing
        self.narrowColumnSpacing = narrowColumnSpacing
        self.rowSpacing = rowSpacing
        self.minimumColumnWidth = minimumColumnWidth
        self.maximumColumnWidth = maximumColumnWidth
    }

    /// The measures of a theme, and the default for each one it does not set or that cannot be drawn.
    public init(palette: HAThemePalette?, isDark: Bool) {
        let defaults = Self()
        func length(_ name: String, atLeast minimum: Double, default standard: CGFloat) -> CGFloat {
            guard let length = palette?.length("ha-view-sections-\(name)", isDark: isDark), length >= minimum else {
                return standard
            }
            return CGFloat(length)
        }
        self.init(
            columnSpacing: length("column-gap", atLeast: 0, default: defaults.columnSpacing),
            narrowColumnSpacing: length("narrow-column-gap", atLeast: 0, default: defaults.narrowColumnSpacing),
            rowSpacing: length("row-gap", atLeast: 0, default: defaults.rowSpacing),
            minimumColumnWidth: length("column-min-width", atLeast: 1, default: defaults.minimumColumnWidth),
            maximumColumnWidth: length("column-max-width", atLeast: 1, default: defaults.maximumColumnWidth)
        )
    }
}
