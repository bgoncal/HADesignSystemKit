#if !os(watchOS)
import Foundation

/// One column of an ``HAWeatherForecastCard``.
///
/// The label is a plain string rather than a date, because whether a column reads "Mon" or "15:00"
/// depends on the forecast's granularity, daily or hourly, which is the app's to decide.
///
/// Frontend counterpart: the `ForecastAttribute` data `hui-weather-forecast-card` renders, rather
/// than an element of its own.
public struct HAWeatherForecastEntry: Identifiable, Sendable {
    /// The day a run of entries belongs to, for a forecast of more than one entry a day.
    public struct Day: Sendable, Equatable {
        public let name: String
        public let isToday: Bool

        public init(_ name: String, isToday: Bool = false) {
            self.name = name
            self.isToday = isToday
        }
    }

    public let id: String
    public let label: String
    public let day: Day?
    public let condition: HAWeatherCondition?
    public let isNight: Bool
    public let high: String?
    public let low: String?

    /// - Parameters:
    ///   - day: the day this entry is the first of, `nil` for the rest of that day.
    ///   - condition: the sky, `nil` leaves its place empty.
    ///   - isNight: whether the entry is of a night, which draws the moon.
    public init(
        id: String,
        label: String,
        day: Day? = nil,
        condition: HAWeatherCondition?,
        isNight: Bool = false,
        high: String?,
        low: String? = nil
    ) {
        self.id = id
        self.label = label
        self.day = day
        self.condition = condition
        self.isNight = isNight
        self.high = high
        self.low = low
    }
}

extension HAWeatherForecastEntry: FrontendComponent {
    public static var frontendComponentName: String { "hui-weather-forecast-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
