#if !os(watchOS)
import SwiftUI

/// The forecast at the foot of ``HAWeatherForecastCard``: spread over the card while it fits, and
/// scrolled sideways when it does not.
struct HAWeatherForecastRow: View {
    let entries: [HAWeatherForecastEntry]
    let size: HAWeatherForecastCardSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            columns
            ScrollView(.horizontal, showsIndicators: false) {
                columns
            }
            .mask(fadingEdges)
        }
    }

    /// Whether a tall card names the days over their entries. A short one names them between.
    private var showsDayHeaders: Bool {
        !size.isShort && entries.contains { $0.day != nil }
    }

    private var columns: some View {
        HStack(alignment: .top, spacing: .zero) {
            ForEach(entries) { entry in
                if size.isShort, let day = entry.day, !day.isToday {
                    dayName(day.name)
                        .frame(minWidth: Self.columnWidth, maxWidth: .infinity)
                }
                column(entry)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
    }

    private static let columnWidth: CGFloat = 48

    private func dayName(_ name: String) -> some View {
        Text(name)
            .haFont(.caption.weight(.bold))
            .haThemedText()
            .lineLimit(1)
            .fixedSize()
    }

    private func column(_ entry: HAWeatherForecastEntry) -> some View {
        VStack(spacing: DesignSystem.Spaces.half) {
            if showsDayHeaders {
                // Keeps its line over the other entries of the day.
                dayName(entry.day?.name ?? " ")
                    .accessibilityHidden(entry.day == nil)
            }
            Text(entry.label)
                .haFont(.caption)
                .haSecondaryText()
            Group {
                if let condition = entry.condition {
                    HAWeatherStateIcon(condition, isNight: entry.isNight, size: size.forecastIconSize)
                } else {
                    Color.clear
                }
            }
            .frame(width: size.forecastIconSize, height: size.forecastIconSize)
            .padding(.vertical, size.forecastIconPadding)
            if let high = entry.high {
                Text(high)
                    .haFont(.callout)
                    .haThemedText()
            }
            if let low = entry.low {
                Text(low)
                    .haFont(.subheadline)
                    .haSecondaryText()
            }
        }
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, DesignSystem.Spaces.half)
        .frame(minWidth: Self.columnWidth, maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var fadingEdges: some View {
        HStack(spacing: .zero) {
            LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                .frame(width: DesignSystem.Spaces.two)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: DesignSystem.Spaces.two)
        }
    }
}

#Preview {
    HAWeatherForecastRow(
        entries: [
            HAWeatherForecastEntry(id: "1", label: "Mon", condition: .sunny, high: "24°", low: "14°"),
            HAWeatherForecastEntry(id: "2", label: "Tue", condition: .rainy, high: "18°", low: "12°"),
        ],
        size: HAWeatherForecastCardSize()
    )
}
#endif
