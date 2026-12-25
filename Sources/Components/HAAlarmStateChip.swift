#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The state an alarm is in, on a pill of its colour: the `ha-assist-chip` at the top of the
/// frontend's `hui-alarm-panel-card`. It pulses while something is about to happen.
public struct HAAlarmStateChip: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.haRadii) private var radii
    @State private var isDimmed = false

    private let state: String
    private let icon: MaterialDesignIcons?
    private let color: Color
    private let pulses: Bool
    private let onTap: (() -> Void)?

    private static let height: CGFloat = 32

    /// - Parameter pulses: Whether it pulses: while the alarm is triggered, arming or pending.
    public init(
        state: String,
        icon: MaterialDesignIcons? = nil,
        color: Color,
        pulses: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.state = state
        self.icon = icon
        self.color = color
        self.pulses = pulses
        self.onTap = onTap
    }

    public var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: DesignSystem.Spaces.one) {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: 18)
                }
                Text(state)
                    .haFont(.subheadline.weight(.medium))
                    .lineLimit(1)
            }
            .foregroundStyle(.white)
            .padding(.leading, icon == nil ? DesignSystem.Spaces.two : DesignSystem.Spaces.one)
            .padding(.trailing, DesignSystem.Spaces.two)
            .frame(minHeight: Self.height)
            .background(color, in: HAPillShape(radius: radii.pill("ha-assist-chip-container-shape")))
        }
        .buttonStyle(.plain)
        .disabled(onTap == nil)
        // `animation: pulse 1s infinite`: out and back in a second.
        .opacity(isDimmed ? 0 : 1)
        .onAppear { updatePulse(pulses) }
        .onChange(of: pulses) { updatePulse($0) }
    }

    private func updatePulse(_ pulses: Bool) {
        if pulses, !reduceMotion {
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                isDimmed = true
            }
        } else {
            // An animation of its own is what ends the repeating one.
            withAnimation(.linear(duration: 0.1)) {
                isDimmed = false
            }
        }
    }
}

#Preview {
    HStack {
        HAAlarmStateChip(state: "Disarmed", icon: .shieldOffIcon, color: .haDisabled) {}
        HAAlarmStateChip(state: "Triggered", icon: .bellRingIcon, color: .haErrorColor, pulses: true) {}
    }
    .padding()
}

extension HAAlarmStateChip: FrontendComponent {
    public static var frontendComponentName: String { "ha-assist-chip" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
