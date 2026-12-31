import HAIconicKit
import SwiftUI

public extension Color {
    /// The colour of a graph's line by its place, as the frontend's `getGraphColorByIndex`: the
    /// theme's own colour for that line (`--graph-color-1` for the first), else the frontend's
    /// colours in turn.
    static func haGraph(_ index: Int) -> Color {
        let index = max(index, 0)
        let standard = (FrontendColors(rawValue: "--color-\(index % haGraphColorCount + 1)") ?? .color1).color
        #if os(watchOS)
        return standard
        #else
        return Color(UIColor.haThemed("graph-color-\(index + 1)", fallback: UIColor(standard)))
        #endif
    }

    /// How many colours the frontend has before it starts over.
    private static var haGraphColorCount: Int { 54 }
}
