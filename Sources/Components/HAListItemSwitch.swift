#if !os(watchOS)
import SwiftUI

/// A row with a switch at its end: a headline that names the switch and a line under it that
/// says what it does. The whole row toggles it. The SwiftUI counterpart of the frontend's
/// `ha-list-item-switch`.
///
/// Inside a `Form` of the system's look (``HAComponentStyle/platformRow``) it is the system's switch.
public struct HAListItemSwitch: View {
    @Environment(\.haComponentStyle) private var style
    private let headline: String
    private let supportingText: String?
    @Binding private var isOn: Bool

    public init(headline: String, supportingText: String? = nil, isOn: Binding<Bool>) {
        self.headline = headline
        self.supportingText = supportingText
        _isOn = isOn
    }

    public var body: some View {
        if style == .platformRow {
            HASwitchField(label: headline, helper: supportingText, isOn: $isOn)
        } else {
            frontendRow
        }
    }

    private var frontendRow: some View {
        Toggle(isOn: $isOn) {
            HAListItemText(headline: headline, supportingText: supportingText, wrapsSupportingText: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.haSwitch)
        // `--ha-row-item-padding-block` and its 48pt minimum height.
        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, minHeight: 48)
    }
}

#Preview {
    VStack(spacing: .zero) {
        HAListItemSwitch(
            headline: "Enabled",
            supportingText: "Disabled entities will not be added to Home Assistant.",
            isOn: .constant(true)
        )
        HAListItemSwitch(
            headline: "Visible",
            supportingText: "Hidden entities will not be included in auto-populated dashboards or when their"
                + " area, device or label is referenced.",
            isOn: .constant(false)
        )
    }
    .padding()
}

extension HAListItemSwitch: FrontendComponent {
    public static var frontendComponentName: String { "ha-list-item-switch" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
