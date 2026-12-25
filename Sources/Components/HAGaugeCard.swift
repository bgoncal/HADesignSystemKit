#if !os(watchOS)
import SwiftUI

/// A dial on a card. The SwiftUI counterpart of the frontend's `hui-gauge-card`.
public struct HAGaugeCard: View {
    private let name: String?
    private let value: Double
    private let min: Double
    private let max: Double
    private let valueText: String?
    private let levels: [HAGaugeLevel]
    private let showsNeedle: Bool
    private let color: Color
    @Environment(\.haCardFillsHeight) private var fillsHeight

    /// - Parameters:
    ///   - showsNeedle: Marks the value with a needle also when there are no `levels`.
    ///   - color: What the arc is filled with when it has no needle.
    public init(
        name: String? = nil,
        value: Double,
        min: Double = 0,
        max: Double = 100,
        valueText: String? = nil,
        levels: [HAGaugeLevel] = [],
        showsNeedle: Bool = false,
        color: Color = .haPrimary
    ) {
        self.name = name
        self.value = value
        self.min = min
        self.max = max
        self.valueText = valueText
        self.levels = levels
        self.showsNeedle = showsNeedle
        self.color = color
    }

    public var body: some View {
        HACard {
            VStack(spacing: .zero) {
                HAGauge(
                    value: value,
                    min: min,
                    max: max,
                    valueText: valueText,
                    levels: levels,
                    showsNeedle: showsNeedle,
                    color: color
                )
                .frame(maxWidth: 250)
                if let name {
                    Text(name)
                        .haFont(.subheadline)
                        .lineLimit(1)
                        // `--ha-line-height-expanded`, twice its 14.
                        .frame(minHeight: 28)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil)
            .padding(DesignSystem.Spaces.oneAndHalf)
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAGaugeCard(name: "Humidity", value: 64, valueText: "64%")
        HAGaugeCard(
            name: "CPU",
            value: 72,
            levels: [
                .init(level: 0, color: .haSuccessColor),
                .init(level: 50, color: .haWarningColor),
                .init(level: 85, color: .haErrorColor),
            ]
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAGaugeCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-gauge-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
