#if !os(watchOS)
import Foundation
import HAIconicKit

/// One entity on the bar of an ``HAPictureGlanceCard``.
public struct HAPictureGlanceItem: Identifiable {
    public let id: String
    public let label: String
    public let icon: MaterialDesignIcons
    public let isActive: Bool
    public let state: String?
    public let isDisabled: Bool

    /// - Parameters:
    ///   - label: What VoiceOver reads: the entity's name and the state it is in.
    ///   - isActive: Whether the icon is lit.
    ///   - state: Small under the icon, for a card asked to show states.
    ///   - isDisabled: Whether tapping it does nothing.
    public init(
        id: String,
        label: String,
        icon: MaterialDesignIcons,
        isActive: Bool = false,
        state: String? = nil,
        isDisabled: Bool = false
    ) {
        self.id = id
        self.label = label
        self.icon = icon
        self.isActive = isActive
        self.state = state
        self.isDisabled = isDisabled
    }
}

extension HAPictureGlanceItem: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-glance-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
