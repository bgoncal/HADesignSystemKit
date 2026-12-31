#if !os(watchOS)
import Charts
import SwiftUI

/// Areas piled up on each other over time, over nothing and under it, with a line over them for what
/// they come to: where a home's power came from and went, and what the home used. The SwiftUI
/// counterpart of the chart of the frontend's `hui-power-sources-graph-card`.
public struct HAStackedAreaChart: View {
    @Environment(\.locale) private var locale
    private let series: [HAStackedAreaSeries]
    private let line: HAStackedAreaSeries?
    private let height: CGFloat
    private let timeZone: TimeZone
    private let domain: ClosedRange<Date>?
    private let axisLabel: ((Date) -> String)?
    private let valueUnit: String?

    /// - Parameters:
    ///   - series: from nothing outwards.
    ///   - line: drawn over the areas, not piled up on them.
    ///   - valueUnit: written over the values.
    public init(
        series: [HAStackedAreaSeries],
        line: HAStackedAreaSeries? = nil,
        height: CGFloat = 200,
        timeZone: TimeZone = .current,
        domain: ClosedRange<Date>? = nil,
        axisLabel: ((Date) -> String)? = nil,
        valueUnit: String? = nil
    ) {
        self.series = series
        self.line = line
        self.height = height
        self.timeZone = timeZone
        self.domain = domain
        self.axisLabel = axisLabel
        self.valueUnit = valueUnit
    }

    public var body: some View {
        let bands = HAStackedAreaBand.bands(of: series)
        Chart {
            ForEach(Array(series.enumerated()), id: \.element.id) { index, area in
                ForEach(bands[index], id: \.date) { band in
                    AreaMark(
                        x: .value("Time", band.date),
                        yStart: .value("From", band.low),
                        yEnd: .value("To", band.high),
                        series: .value("Series", area.id)
                    )
                    .foregroundStyle(area.color.opacity(0.5))
                }
            }
            if let line {
                ForEach(line.points, id: \.date) { point in
                    LineMark(
                        x: .value("Time", point.date),
                        y: .value("Value", point.value),
                        series: .value("Series", line.id)
                    )
                    .foregroundStyle(line.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, lineJoin: .round))
                }
            }
            RuleMark(y: .value("Nothing", 0))
                .foregroundStyle(Color(uiColor: .separator))
                .lineStyle(StrokeStyle(lineWidth: 1))
        }
        .chartLegend(.hidden)
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine()
                AxisValueLabel()
            }
        }
        .modify { chart in
            if let domain {
                chart.chartXScale(domain: domain)
            } else {
                chart
            }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisGridLine()
                AxisValueLabel {
                    if let date = value.as(Date.self) {
                        Text(axisLabel?(date) ?? date.formatted(
                            Date.FormatStyle(locale: locale, timeZone: timeZone).hour()
                        ))
                    }
                }
            }
        }
        .haFont(.system(size: 12))
        .padding(.top, valueUnit == nil ? 0 : DesignSystem.Spaces.two)
        .overlay(alignment: .topLeading) {
            if let valueUnit {
                Text(valueUnit)
                    .haFont(.system(size: 12))
                    .haTextStyle(.primary)
                    .padding(.leading, DesignSystem.Spaces.three)
            }
        }
        .frame(height: height)
    }
}

/// 2026-08-29 00:00 UTC, so that the areas are in the same places every time.
private let sampleStackedAreaStart = Date(timeIntervalSince1970: 1_787_961_600)

private func sampleStackedArea(_ id: String, _ color: Color, _ value: (Double) -> Double) -> HAStackedAreaSeries {
    HAStackedAreaSeries(id: id, name: id, color: color, points: (0 ... 24).map { hour in
        .init(date: sampleStackedAreaStart.addingTimeInterval(Double(hour) * 3600), value: value(Double(hour)))
    })
}

#Preview {
    HAStackedAreaChart(
        series: [
            sampleStackedArea("Solar", .haWarningColor) { max(0, 3 - abs($0 - 13) * 0.5) },
            sampleStackedArea("Grid", .haPrimary) { abs($0 - 13) * 0.15 },
            sampleStackedArea("Returned", .purple) { min(0, abs($0 - 13) * 0.4 - 1.6) },
        ],
        line: sampleStackedArea("Used", .primary) { 0.6 + abs($0 - 13) * 0.05 },
        timeZone: TimeZone(identifier: "UTC") ?? .gmt,
        valueUnit: "kW"
    )
    .padding()
}

extension HAStackedAreaChart: FrontendComponent {
    public static var frontendComponentName: String { "hui-power-sources-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
