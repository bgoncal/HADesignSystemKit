#if !os(watchOS)
import SwiftUI

/// A half-circle dial reading a value between a minimum and a maximum. The SwiftUI counterpart of
/// the frontend's `ha-gauge`.
///
/// Two ways to read it, as in the frontend: by default the arc fills up to the value; with a needle
/// the arc is banded by its `levels` and a teardrop on it marks the value instead. This is a
/// different shape from `WidgetGaugeArcView`, which sweeps 270° for the Home Screen: they are not
/// interchangeable.
///
/// It is as wide as it is offered, and 55 hundredths of that tall. In a card whose height is set from
/// outside it is as large as fits.
public struct HAGauge: View {
    @Environment(\.haTextColors) private var textColors
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @Environment(\.haCardFillsHeight) private var fillsHeight

    private let value: Double
    private let min: Double
    private let max: Double
    private let valueText: String?
    private let levels: [HAGaugeLevel]
    private let showsNeedle: Bool
    private let color: Color

    /// - Parameters:
    ///   - valueText: Overrides the formatted number in the dial: the value with its unit, or the
    ///     words of the band it is in.
    ///   - levels: Colour bands. Passing any switches the gauge to its needle form.
    ///   - showsNeedle: Marks the value with a needle also when there are no bands.
    ///   - color: What the arc is filled with when it has no needle: the frontend's severity colour
    ///     for the value, when the card has one.
    public init(
        value: Double,
        min: Double = 0,
        max: Double = 100,
        valueText: String? = nil,
        levels: [HAGaugeLevel] = [],
        showsNeedle: Bool = false,
        color: Color = .haPrimary
    ) {
        self.value = value
        self.min = min
        self.max = max
        self.valueText = valueText
        self.levels = levels
        self.showsNeedle = showsNeedle || !levels.isEmpty
        self.color = color
    }

    public var body: some View {
        HAGaugeLayout(fitsHeight: fillsHeight) {
            GeometryReader { proxy in
                dial(width: proxy.size.width)
                reading(size: proxy.size)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Where a value sits on the dial, `0...1` across the half circle. Out-of-range values are
    /// pinned to the ends rather than sweeping past them.
    private func fraction(for value: Double) -> Double {
        guard max > min else { return 0 }
        return Swift.min(Swift.max((value - min) / (max - min), 0), 1)
    }

    /// The bands in order. What is under the lowest is a band of its own, in the info colour.
    private var bands: [HAGaugeLevel] {
        let sorted = levels.sorted { $0.level < $1.level }
        guard let first = sorted.first, first.level != min else { return sorted }
        return [HAGaugeLevel(level: min, color: FrontendColors.infoColor.color)] + sorted
    }

    private func dial(width: CGFloat) -> some View {
        let lineWidth = width * 0.12
        return ZStack {
            HAGaugeArc(start: 0, end: 1)
                .stroke(FrontendColors.primaryBackgroundColor.color, lineWidth: lineWidth)
            if showsNeedle {
                // Each band runs to the end and the next covers it, so no seam shows between them.
                ForEach(bands) { band in
                    HAGaugeArc(start: fraction(for: band.level), end: 1)
                        .stroke(band.color, lineWidth: lineWidth)
                }
                let needle = HAGaugeNeedle(fraction: fraction(for: value))
                needle.fill(textColors.primary)
                needle.stroke(Color.haCardBackground, style: StrokeStyle(lineWidth: width / 100, lineCap: .round))
            } else {
                HAGaugeArc(start: 0, end: fraction(for: value))
                    .stroke(color, lineWidth: lineWidth)
            }
        }
        .animation(reducesMotion ? nil : .easeInOut(duration: 1), value: value)
        .accessibilityHidden(true)
    }

    /// The value in the well of the half circle, as large as the well has room for.
    private func reading(size: CGSize) -> some View {
        Text(valueText ?? value.formatted())
            .haFont(.system(size: size.width * 0.18))
            .lineLimit(1)
            .minimumScaleFactor(0.2)
            .frame(maxWidth: size.width * 0.55)
            .padding(.bottom, size.height * 0.1)
            .frame(width: size.width, height: size.height, alignment: .bottom)
    }
}

#Preview("Filled") {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAGauge(value: 64, valueText: "64%")
        HAGauge(value: 0)
        HAGauge(value: 100)
    }
    .frame(width: 200)
    .padding()
}

#Preview("Needle") {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAGauge(
            value: 72,
            levels: [
                .init(level: 20, color: .haSuccessColor),
                .init(level: 50, color: .haWarningColor),
                .init(level: 85, color: .haErrorColor),
            ]
        )
        HAGauge(value: 10, valueText: "A long reading", showsNeedle: true)
    }
    .frame(width: 200)
    .padding()
}

extension HAGauge: FrontendComponent {
    public static var frontendComponentName: String { "ha-gauge" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
