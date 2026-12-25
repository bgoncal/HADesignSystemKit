#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The upper part of ``HAWeatherForecastCard``: the sky, what it is called over the name, and the
/// temperature answering from the trailing edge over one more reading.
struct HAWeatherForecastCurrentView: View {
    let name: String
    let current: HAWeatherForecastCard.Current
    let size: HAWeatherForecastCardSize

    var body: some View {
        let isTiny = size.width == .tiny
        let layout = isTiny
            ? AnyLayout(VStackLayout(spacing: DesignSystem.Spaces.half))
            : AnyLayout(HStackLayout(spacing: DesignSystem.Spaces.two))
        layout {
            sky
            info
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var sky: some View {
        Group {
            if let condition = current.condition {
                HAWeatherStateIcon(condition, size: size.iconSize)
            } else {
                HAStateGlyph(icon: current.icon, size: size.iconSize, color: FrontendColors.stateIconColor.color)
            }
        }
        .frame(width: size.iconSize, height: size.iconSize)
    }

    @ViewBuilder private var info: some View {
        if size.width <= .veryNarrow {
            VStack(alignment: size.width == .tiny ? .center : .leading, spacing: .zero) {
                state
                temperature
            }
            .frame(maxWidth: .infinity, alignment: size.width == .tiny ? .center : .leading)
        } else {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                VStack(alignment: .leading, spacing: .zero) {
                    state
                    Text(name)
                        .haFont(.subheadline)
                        .haSecondaryText()
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .trailing, spacing: .zero) {
                    temperature
                    attribute
                }
                // The state gives way first, as it is the text that can be long.
                .layoutPriority(1)
            }
        }
    }

    private var state: some View {
        Text(current.state)
            .haFont(size.stateFont)
            .haThemedText()
            .lineLimit(1)
    }

    @ViewBuilder private var temperature: some View {
        if let temperature = current.temperature {
            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.half) {
                Text(temperature)
                    .haFont(size.stateFont)
                if let unit = current.unit {
                    Text(unit)
                        .haFont(size.unitFont)
                }
            }
            .haThemedText()
            .lineLimit(1)
        }
    }

    @ViewBuilder private var attribute: some View {
        if let attribute = current.attribute {
            HStack(spacing: DesignSystem.Spaces.half) {
                if let icon = current.attributeIcon {
                    MaterialDesignIconsImage(icon: icon, size: 20)
                        .accessibilityHidden(true)
                }
                Text(attribute)
                    .haFont(.subheadline)
                    .lineLimit(1)
            }
            .haSecondaryText()
        }
    }
}

#Preview {
    HAWeatherForecastCurrentView(
        name: "Home",
        current: .init(
            condition: .sunny,
            state: "Sunny",
            temperature: "21.6",
            unit: "°C",
            attribute: "18 °C / 7 °C"
        ),
        size: HAWeatherForecastCardSize()
    )
    .padding()
}
#endif
