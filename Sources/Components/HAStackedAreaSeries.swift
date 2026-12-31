#if !os(watchOS)
import SwiftUI

/// One of the areas an ``HAStackedAreaChart`` piles up, or the line it draws over them.
public struct HAStackedAreaSeries: Identifiable, Equatable {
    public struct Point: Equatable {
        public let date: Date
        /// Over nothing, or under it.
        public let value: Double

        public init(date: Date, value: Double) {
            self.date = date
            self.value = value
        }
    }

    public let id: String
    public let name: String
    public let color: Color
    /// At the same moments in every series of a chart.
    public let points: [Point]

    public init(id: String, name: String, color: Color, points: [Point]) {
        self.id = id
        self.name = name
        self.color = color
        self.points = points
    }
}
#endif
