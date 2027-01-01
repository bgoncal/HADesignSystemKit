#if os(macOS)
import SFSafeSymbols
import SwiftUI

/// A month of days to pick one from, with a dot under each day for each calendar that has something
/// on it: the month view of the calendar page. AppKit has no calendar to put the dots in, so the month
/// is drawn here. The month shown is followed, for its events to be read.
public struct HACalendarMonthView: View {
    @Binding private var selection: DateComponents
    @Binding private var visibleMonth: DateComponents
    /// The colours of the dots under a day, by its year, month and day.
    private let dots: [DateComponents: [Color]]
    private let calendar: Calendar

    /// - Parameters:
    ///   - selection: the day picked, as its year, month and day.
    ///   - visibleMonth: the month on screen, as its year and month.
    public init(
        selection: Binding<DateComponents>,
        visibleMonth: Binding<DateComponents>,
        dots: [DateComponents: [Color]],
        calendar: Calendar,
        locale: Locale = .current
    ) {
        _selection = selection
        _visibleMonth = visibleMonth
        self.dots = dots
        var calendar = calendar
        calendar.locale = locale
        self.calendar = calendar
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            header
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 7),
                spacing: DesignSystem.Spaces.half
            ) {
                ForEach(Self.weekdays(of: calendar).indices, id: \.self) { index in
                    Text(Self.weekdays(of: calendar)[index])
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ForEach(Self.days(of: visibleMonth, in: calendar).indices, id: \.self) { index in
                    if let day = Self.days(of: visibleMonth, in: calendar)[index] {
                        dayButton(day)
                    } else {
                        Color.clear.frame(height: Self.dayHeight)
                    }
                }
            }
        }
        .padding(.vertical, DesignSystem.Spaces.one)
    }

    private static let dayHeight: CGFloat = 36

    private var header: some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Button { move(by: -1) } label: { Image(systemSymbol: .chevronBackward) }
                .keyboardShortcut(.leftArrow, modifiers: .command)
            Button { move(by: 1) } label: { Image(systemSymbol: .chevronForward) }
                .keyboardShortcut(.rightArrow, modifiers: .command)
        }
        .buttonStyle(.borderless)
    }

    private var title: String {
        guard let date = calendar.date(from: visibleMonth) else {
            return ""
        }
        var style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone).month(.wide).year()
        style.locale = calendar.locale ?? .current
        return date.formatted(style)
    }

    private func dayButton(_ day: DateComponents) -> some View {
        let isSelected = day == selection
        let isToday = day == calendar.dateComponents([.year, .month, .day], from: Date()).dayOnly
        return Button {
            selection = day
        } label: {
            VStack(spacing: 2) {
                Text(verbatim: "\(day.day ?? 0)")
                    .fontWeight(isToday || isSelected ? .semibold : .regular)
                    .foregroundStyle(isToday || isSelected ? Color.haPrimary : .primary)
                HStack(spacing: 2) {
                    ForEach(Array((dots[day] ?? []).prefix(3).enumerated()), id: \.offset) { _, color in
                        Circle().fill(color).frame(width: 5, height: 5)
                    }
                }
                .frame(height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: Self.dayHeight)
            .background(
                isSelected ? Color.haPrimary.opacity(0.15) : .clear,
                in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func move(by months: Int) {
        guard let date = calendar.date(from: visibleMonth),
              let moved = calendar.date(byAdding: .month, value: months, to: date) else {
            return
        }
        let month = calendar.dateComponents([.year, .month], from: moved)
        visibleMonth = DateComponents(year: month.year, month: month.month)
    }

    /// The initials over the columns, from the calendar's first day of the week.
    static func weekdays(of calendar: Calendar) -> [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// The days of a month, after as many empty places as the week has days before its first.
    static func days(of month: DateComponents, in calendar: Calendar) -> [DateComponents?] {
        guard let start = calendar.date(from: DateComponents(year: month.year, month: month.month, day: 1)),
              let range = calendar.range(of: .day, in: .month, for: start) else {
            return []
        }
        let leading = (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
        return Array(repeating: nil, count: leading) + range.map {
            DateComponents(year: month.year, month: month.month, day: $0)
        }
    }
}

private extension DateComponents {
    /// Its year, month and day, and nothing else, to be compared with another day.
    var dayOnly: DateComponents {
        DateComponents(year: year, month: month, day: day)
    }
}

#Preview {
    HACalendarMonthView(
        selection: .constant(DateComponents(year: 2027, month: 1, day: 6)),
        visibleMonth: .constant(DateComponents(year: 2027, month: 1)),
        dots: [DateComponents(year: 2027, month: 1, day: 6): [.blue, .orange]],
        calendar: .current
    )
    .padding()
}

extension HACalendarMonthView: FrontendComponent {
    public static var frontendComponentName: String { "ha-full-calendar" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
