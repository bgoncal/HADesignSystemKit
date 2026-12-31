#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The parts of a switch that a theme can colour, each with a colour for on and one for off.
enum HASwitchPart: CaseIterable {
    case track
    case trackBorder
    case thumb
    case thumbBorder

    /// The theme's `--ha-switch-*` colour for it where it is drawn, else what the frontend has it fall back to.
    func color(isOn: Bool) -> Color {
        Color(UIColor.haThemed(variable(isOn: isOn), fallback: UIColor(fallback(isOn: isOn))))
    }

    func variable(isOn: Bool) -> String {
        let name = switch self {
        case .track: "background-color"
        case .trackBorder: "border-color"
        case .thumb: "thumb-background-color"
        case .thumbBorder: "thumb-border-color"
        }
        return isOn ? "ha-switch-checked-\(name)" : "ha-switch-\(name)"
    }

    private func fallback(isOn: Bool) -> Color {
        switch self {
        case .track: isOn ? .haPrimaryNormalFill : .haDisabledQuietFill
        case .trackBorder: isOn ? .haBorderPrimaryLoud : .haBorderNeutralNormal
        case .thumb, .thumbBorder: isOn ? .haOnPrimaryNormal : .haOnNeutralNormal
        }
    }
}
#endif
