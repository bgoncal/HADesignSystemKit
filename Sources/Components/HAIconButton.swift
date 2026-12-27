#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// An icon that does something, with no ground of its own. The SwiftUI counterpart of the
/// frontend's `ha-icon-button`: the glyph is 24 points, what takes the touch 44 at least.
public struct HAIconButton: View {
    @Environment(\.haTextColors) private var textColors
    @Environment(\.isEnabled) private var isEnabled

    private let icon: MaterialDesignIcons
    private let label: String
    private let color: Color?
    private let action: () -> Void

    /// - Parameters:
    ///   - label: The accessibility name. The frontend uses the same string as the button's title.
    ///   - color: The glyph's colour while the button can be used, instead of the secondary text's.
    public init(
        icon: MaterialDesignIcons,
        label: String,
        color: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.label = label
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(isEnabled ? color ?? textColors.secondary : Color.haDisabledText)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        // Borderless, so that a row holding several is not one button for all of them.
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
    }
}

extension HAIconButton: FrontendComponent {
    public static var frontendComponentName: String { "ha-icon-button" }
    public static var frontendComponentVersion: String { "2026-12-27" }
}

#Preview {
    HStack {
        HAIconButton(icon: .pencilIcon, label: "Edit") {}
        HAIconButton(icon: .deleteIcon, label: "Delete") {}
            .disabled(true)
    }
    .padding()
}
#endif
