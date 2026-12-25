#if !os(watchOS)
import SwiftUI

/// The frontend's button at the size its dialogs and forms use it: a 40pt pill with medium
/// 14pt words, filled for the action a form is for, or bare for the one beside it. The SwiftUI
/// counterpart of `ha-button` at its default size, where ``HAButtonStyle`` is the app's own
/// full-width button.
public struct HACompactButtonStyle: ButtonStyle {
    @Environment(\.haRadii) private var radii

    /// What the button is for, which decides its colour.
    public enum Variant: String, CaseIterable, Sendable {
        /// The action the form is for.
        case brand
        /// An action that cannot be taken back.
        case danger
    }

    /// How much the button stands out.
    public enum Appearance: String, CaseIterable, Sendable {
        /// Filled with the variant's colour.
        case filled
        /// Words in the variant's colour on nothing.
        case plain
        /// Words in the variant's colour on a quiet fill of it: the frontend's `filled`, where its
        /// `accent` is what this package calls ``filled``.
        case quiet
    }

    /// How tall the button is: `ha-button`'s `size`.
    public enum Size: String, CaseIterable, Sendable {
        case small
        case medium

        var height: CGFloat {
            switch self {
            case .small: 32
            case .medium: 40
            }
        }

        var padding: CGFloat {
            switch self {
            case .small: DesignSystem.Spaces.oneAndHalf
            case .medium: DesignSystem.Spaces.two
            }
        }
    }

    @Environment(\.isEnabled) private var isEnabled
    private let variant: Variant
    private let appearance: Appearance
    private let size: Size

    public init(variant: Variant = .brand, appearance: Appearance = .filled, size: Size = .medium) {
        self.variant = variant
        self.appearance = appearance
        self.size = size
    }

    private var color: Color {
        switch variant {
        case .brand: .haPrimary
        case .danger: .haErrorColor
        }
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .haFont(.system(size: 14, weight: .medium))
            .foregroundStyle(foreground)
            .padding(.horizontal, size.padding)
            .frame(minHeight: size.height)
            .background(background.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(HAPillShape(radius: radii.pill("ha-button-border-radius")))
            .contentShape(HAPillShape(radius: radii.pill("ha-button-border-radius")))
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    HADesignSystemEnvironment.current.playHaptic(.tap)
                }
            }
    }

    private var foreground: Color {
        guard isEnabled else {
            return appearance == .filled ? .white : .haDisabledText
        }
        return appearance == .filled ? .white : color
    }

    private var background: Color {
        switch appearance {
        case .filled: isEnabled ? color : .haDisabled
        case .plain: .clear
        case .quiet: (isEnabled ? color : .haDisabled).opacity(HAButtonStylesConstants.quietFillOpacity)
        }
    }
}

public extension ButtonStyle where Self == HACompactButtonStyle {
    /// The frontend's button at the size its forms use it.
    static func haCompact(
        _ variant: HACompactButtonStyle.Variant = .brand,
        appearance: HACompactButtonStyle.Appearance = .filled,
        size: HACompactButtonStyle.Size = .medium
    ) -> HACompactButtonStyle {
        HACompactButtonStyle(variant: variant, appearance: appearance, size: size)
    }
}

#Preview {
    HStack {
        Button("Delete") {}.buttonStyle(.haCompact(.danger, appearance: .plain))
        Button("Delete") {}.buttonStyle(.haCompact(.danger, appearance: .plain)).disabled(true)
        Button("Update") {}.buttonStyle(.haCompact())
        Button("Update") {}.buttonStyle(.haCompact()).disabled(true)
        Button("Arm home") {}.buttonStyle(.haCompact(appearance: .quiet, size: .small))
    }
    .padding()
}

extension HACompactButtonStyle: FrontendComponent {
    public static var frontendComponentName: String { "ha-button" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
