#if !os(watchOS)
import SwiftUI

private struct WidgetIsReloadingEnvironmentKey: EnvironmentKey {
    static let defaultValue = false
}

private struct WidgetReloadTriggerEnvironmentKey: EnvironmentKey {
    static let defaultValue: Binding<Bool>? = nil
}

public extension EnvironmentValues {
    /// Whether the widget was asked to reload and its next entry has not arrived yet. Values drawn
    /// with `widgetReloadingValue()` are placeholders meanwhile.
    var widgetIsReloading: Bool {
        get { self[WidgetIsReloadingEnvironmentKey.self] }
        set { self[WidgetIsReloadingEnvironmentKey.self] = newValue }
    }

    /// What the reload control flips. `nil` outside a ``WidgetReloadToggleStyle``, where the control
    /// has to run the reload itself.
    var widgetReloadTrigger: Binding<Bool>? {
        get { self[WidgetReloadTriggerEnvironmentKey.self] }
        set { self[WidgetReloadTriggerEnvironmentKey.self] = newValue }
    }
}
#endif
