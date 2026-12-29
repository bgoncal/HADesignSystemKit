#if !os(watchOS)
import SwiftUI

/// Where the reload controls of a widget are, for `widgetReloadSurroundings(_:)` to stay clear of.
struct WidgetReloadControlBoundsKey: PreferenceKey {
    static let defaultValue: [Anchor<CGRect>] = []

    static func reduce(value: inout [Anchor<CGRect>], nextValue: () -> [Anchor<CGRect>]) {
        value.append(contentsOf: nextValue())
    }
}
#endif
