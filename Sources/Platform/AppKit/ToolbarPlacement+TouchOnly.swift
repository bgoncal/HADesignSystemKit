#if os(macOS)
import SwiftUI

/// The bars of iOS, on a Mac: the window's toolbar is its navigation bar, and it has no tab bar.
public extension ToolbarPlacement {
    static var navigationBar: ToolbarPlacement { .windowToolbar }
    static var tabBar: ToolbarPlacement { .automatic }
    static var bottomBar: ToolbarPlacement { .automatic }
}
#endif
