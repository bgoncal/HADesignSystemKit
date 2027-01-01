#if os(macOS)
import SwiftUI

public extension SearchFieldPlacement {
    enum HAMacDrawerDisplayMode {
        case automatic
        case always
    }

    /// Under the navigation bar on iOS; in the window's toolbar on a Mac.
    static var navigationBarDrawer: SearchFieldPlacement { .automatic }

    static func navigationBarDrawer(displayMode _: HAMacDrawerDisplayMode) -> SearchFieldPlacement { .automatic }
}
#endif
