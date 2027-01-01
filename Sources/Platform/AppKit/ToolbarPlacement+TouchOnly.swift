#if os(macOS)
import SwiftUI

/// The bars of iOS, for screens that show and hide them. A Mac window has neither: its toolbar holds the
/// buttons that close it, so what hides a navigation bar must leave it alone.
public extension ToolbarPlacement {
    static var navigationBar: ToolbarPlacement { touchOnly }
    static var tabBar: ToolbarPlacement { touchOnly }
    static var bottomBar: ToolbarPlacement { touchOnly }

    /// A bar no window has, for which showing or hiding does nothing.
    private static var touchOnly: ToolbarPlacement {
        if #available(macOS 14.0, *) {
            .accessoryBar(id: "ha.touch-only-bar")
        } else {
            .automatic
        }
    }
}
#endif
