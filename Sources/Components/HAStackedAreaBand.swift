#if !os(watchOS)
import Foundation

/// Where one series is on an ``HAStackedAreaChart`` at a moment: on top of what is over nothing before
/// it, or beneath what is under it.
struct HAStackedAreaBand: Equatable {
    let date: Date
    let low: Double
    let high: Double

    /// The bands of each series, in their order. What is over nothing and what is under it are piled
    /// up apart.
    static func bands(of series: [HAStackedAreaSeries]) -> [[HAStackedAreaBand]] {
        var over: [Date: Double] = [:]
        var under: [Date: Double] = [:]
        return series.map { line in
            // Where it is nothing, a series stays on the side it is on otherwise.
            let isUnder = line.points.contains { $0.value < 0 } && !line.points.contains { $0.value > 0 }
            return line.points.map { point in
                if point.value > 0 || point.value == 0 && !isUnder {
                    let low = over[point.date] ?? 0
                    over[point.date] = low + point.value
                    return HAStackedAreaBand(date: point.date, low: low, high: low + point.value)
                }
                let high = under[point.date] ?? 0
                under[point.date] = high + point.value
                return HAStackedAreaBand(date: point.date, low: high + point.value, high: high)
            }
        }
    }
}
#endif
