#if os(macOS)
import SwiftUI

@available(macOS 15.0, *)
public extension NavigationTransition where Self == AutomaticNavigationTransition {
    /// A Mac's sheets and pages come in the system's own way, out of nothing in particular.
    static func zoom(sourceID: some Hashable, in namespace: Namespace.ID) -> AutomaticNavigationTransition {
        .automatic
    }
}

@available(macOS 26.0, *)
public extension ToolbarContent {
    func matchedTransitionSource(id: some Hashable, in namespace: Namespace.ID) -> some ToolbarContent {
        self
    }
}
#endif
