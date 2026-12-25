#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The weather now over a row of forecast columns. The SwiftUI counterpart of the frontend's
/// `hui-weather-forecast-card`.
///
/// It lays itself out by its own size, as the frontend's does: a narrow card has smaller texts, a
/// very narrow one leaves the name out, and a card with room to spare draws the sky larger.
public struct HAWeatherForecastCard: View {
    /// The weather at this moment.
    public struct Current {
        public let condition: HAWeatherCondition?
        public let icon: MaterialDesignIcons
        public let state: String
        public let temperature: String?
        public let unit: String?
        public let attributeIcon: MaterialDesignIcons?
        public let attribute: String?

        /// - Parameters:
        ///   - condition: the sky, drawn as the frontend's illustration.
        ///   - icon: drawn when there is no such condition.
        ///   - attribute: the short reading under the temperature, such as today's high and low.
        public init(
            condition: HAWeatherCondition?,
            icon: MaterialDesignIcons = .weatherCloudyIcon,
            state: String,
            temperature: String? = nil,
            unit: String? = nil,
            attributeIcon: MaterialDesignIcons? = nil,
            attribute: String? = nil
        ) {
            self.condition = condition
            self.icon = icon
            self.state = state
            self.temperature = temperature
            self.unit = unit
            self.attributeIcon = attributeIcon
            self.attribute = attribute
        }
    }

    @Environment(\.haCardFillsHeight) private var fillsHeight
    @State private var measured: CGSize = .zero

    private let name: String
    private let current: Current?
    private let forecast: [HAWeatherForecastEntry]

    /// - Parameter current: `nil` for a card of only the forecast.
    public init(name: String, current: Current?, forecast: [HAWeatherForecastEntry] = []) {
        self.name = name
        self.current = current
        self.forecast = forecast
    }

    public var body: some View {
        let size = HAWeatherForecastCardSize(measured, fillsHeight: fillsHeight)
        HACard {
            VStack(spacing: size.forecastSpacing) {
                if let current {
                    HAWeatherForecastCurrentView(name: name, current: current, size: size)
                        .padding(.horizontal, DesignSystem.Spaces.two)
                }
                if !forecast.isEmpty {
                    HAWeatherForecastRow(entries: forecast, size: size)
                }
            }
            .padding(.vertical, DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil)
            .background {
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { measured = proxy.size }
                        .onChange(of: proxy.size) { measured = $0 }
                }
            }
        }
    }
}

private let sampleForecast = [
    HAWeatherForecastEntry(id: "1", label: "Mon", condition: .sunny, high: "24°", low: "14°"),
    HAWeatherForecastEntry(id: "2", label: "Tue", condition: .partlyCloudy, high: "22°", low: "13°"),
    HAWeatherForecastEntry(id: "3", label: "Wed", condition: .rainy, high: "18°", low: "12°"),
    HAWeatherForecastEntry(id: "4", label: "Thu", condition: .cloudy, high: "19°", low: "11°"),
]

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAWeatherForecastCard(
            name: "Home",
            current: .init(
                condition: .partlyCloudy,
                state: "Partly cloudy",
                temperature: "21",
                unit: "°C",
                attribute: "24 °C / 14 °C"
            ),
            forecast: sampleForecast
        )
        HAWeatherForecastCard(
            name: "Home",
            current: .init(condition: .sunny, state: "Sunny", temperature: "24", unit: "°C")
        )
        HAWeatherForecastCard(name: "Home", current: nil, forecast: sampleForecast)
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAWeatherForecastCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-weather-forecast-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
