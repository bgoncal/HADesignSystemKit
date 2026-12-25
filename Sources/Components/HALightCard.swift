#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// A light as a single large bulb in a ring that dims it, its name beneath, and an overflow control
/// in the corner. The SwiftUI counterpart of the frontend's `hui-light-card`.
///
/// The icon carries the state — bright when on, dim when off, grey when unavailable — which is why
/// the caller passes the colour rather than a boolean.
public struct HALightCard: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight
    @State private var width: CGFloat = 0
    /// The brightness being set, read out over the name for a moment.
    @State private var settingBrightness: Double?

    private let name: String
    private let icon: MaterialDesignIcons
    private let color: Color
    private let secondary: String?
    private let isDisabled: Bool
    private let onTap: (() -> Void)?
    private let onMore: (() -> Void)?
    private let onHold: (() -> Void)?
    private let brightness: Binding<Double>?

    /// - Parameters:
    ///   - secondary: A line over the name, which the frontend uses to say "Unavailable".
    ///   - isDisabled: Whether neither the bulb nor its ring can be used.
    ///   - brightness: 1 to 100, for a light that can be dimmed: the bulb then sits inside a ring
    ///     that sets it. Without one the ring's room stays empty.
    public init(
        name: String,
        icon: MaterialDesignIcons = .lightbulbIcon,
        color: Color = .haWarningColor,
        secondary: String? = nil,
        isDisabled: Bool = false,
        onTap: (() -> Void)? = nil,
        onMore: (() -> Void)? = nil,
        onHold: (() -> Void)? = nil,
        brightness: Binding<Double>? = nil
    ) {
        self.name = name
        self.icon = icon
        self.color = color
        self.secondary = secondary
        self.isDisabled = isDisabled
        self.onTap = onTap
        self.onMore = onMore
        self.onHold = onHold
        self.brightness = brightness
    }

    /// `#slider { max-width: 200px; min-width: 100px }` in the card's padding.
    private var ringDiameter: CGFloat {
        guard width > 0 else {
            return 200
        }
        return min(200, max(100, width - 2 * DesignSystem.Spaces.two))
    }

    public var body: some View {
        HACard {
            VStack(spacing: .zero) {
                ZStack {
                    if let brightness {
                        ring(brightness)
                    }
                    bulb
                }
                .frame(width: ringDiameter, height: ringDiameter)
                .padding(DesignSystem.Spaces.two)
                info
                    // `#info { margin-top: -56px }`: over the gap at the foot of the ring.
                    .padding(.top, -DesignSystem.Spaces.seven)
            }
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil)
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { width = proxy.size.width }
                        .onChange(of: proxy.size.width) { width = $0 }
                }
            }
            .overlay(alignment: .topTrailing) { moreButton }
        }
        // `.contain` rather than `.combine`: the card holds a More information button, and
        // combining swallows it into the card so it can never be focused on its own.
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(name))
        .task(id: settingBrightness) {
            guard settingBrightness != nil else {
                return
            }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            guard !Task.isCancelled else {
                return
            }
            withAnimation(.easeOut(duration: 0.5)) {
                settingBrightness = nil
            }
        }
    }

    private func ring(_ brightness: Binding<Double>) -> some View {
        HAControlCircularSlider(
            value: Binding {
                brightness.wrappedValue
            } set: { value in
                settingBrightness = value
                brightness.wrappedValue = value
            },
            scale: HACircularSliderScale(min: 1, max: 100, step: 1),
            isDisabled: isDisabled,
            diameter: ringDiameter,
            trackColor: FrontendColors.sliderTrackColor.color,
            trackOpacity: 1,
            // The theme's colour, whatever colour the light has.
            activeColor: .haPrimary,
            label: HADesignSystemEnvironment.current.strings.lightBrightness
        )
    }

    private var bulb: some View {
        Button {
            onTap?()
        } label: {
            // `.light-button { width: 60%; height: 60% }` of the ring.
            MaterialDesignIconsImage(icon: icon, size: ringDiameter * 0.6)
                .foregroundStyle(color)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        // As in the frontend, it is the bulb that is held, not the card.
        .haHoldAction(onHold, isOverButton: true)
        .disabled(isDisabled || onTap == nil)
        .accessibilityLabel(Text(name))
    }

    private var info: some View {
        VStack(spacing: .zero) {
            Text(secondary ?? settingBrightness.map { "\(Int($0.rounded())) %" } ?? " ")
                .frame(minHeight: Self.lineHeight)
                .accessibilityHidden(secondary == nil)
            Text(name)
                .frame(minHeight: Self.lineHeight)
                // The bulb says it.
                .accessibilityHidden(true)
        }
        .haFont(.title3)
        .lineLimit(1)
        .padding(DesignSystem.Spaces.two)
        .allowsHitTesting(false)
    }

    private static let lineHeight: CGFloat = 28

    @ViewBuilder private var moreButton: some View {
        if let onMore {
            Button(action: onMore) {
                MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                    .haSecondaryText()
                    .frame(width: DesignSystem.Spaces.six, height: DesignSystem.Spaces.six)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.moreInformation))
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HALightCard(name: "Bed Light", onTap: {}, onMore: {}, brightness: .constant(70))
        HALightCard(name: "Dining Room", color: .haWarningColor.opacity(0.6), onTap: {}, onMore: {})
        HALightCard(name: "Lost Light", color: .haDisabled, secondary: "Unavailable", isDisabled: true, onMore: {})
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HALightCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-light-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
