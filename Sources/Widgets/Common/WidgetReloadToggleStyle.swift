#if !os(watchOS)
import SwiftUI

/// Makes a whole widget the label of the toggle that reloads it, so that its values turn into
/// placeholders the moment the reload control is tapped.
///
/// WidgetKit archives a toggle in both of its states and shows the other one on the tap itself,
/// before any code of the widget runs. Nothing else gets a widget to redraw that early: an entry
/// that says "loading" costs a second reload, which iOS may put off with the placeholders on screen.
/// The next entry carries a toggle that is off again, which is what brings the values back.
///
/// WidgetKit gives a toggle every tap inside its frame that no control nested in it takes. Leave the
/// taps beside the reload control to something else with `widgetReloadSurroundings(_:)`.
public struct WidgetReloadToggleStyle: ToggleStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .environment(\.widgetIsReloading, configuration.isOn)
            .environment(\.widgetReloadTrigger, configuration.$isOn)
            // The widget is still made of its own elements, not one switch.
            .accessibilityElement(children: .contain)
    }
}
#endif
