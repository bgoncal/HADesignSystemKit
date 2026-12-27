#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// What an entity did, newest first: a line per change under the day it happened on, the day's
/// lines joined by a rail. The SwiftUI counterpart of the list in the frontend's
/// `ha-more-info-logbook`, which is `ha-logbook` with its entries in the `inline` layout.
public struct HAMoreInfoLogbook: View {
    private let days: [HAMoreInfoLogbookDay]
    private let emptyText: String
    private let onOpen: (HAMoreInfoLogbookEntry) -> Void
    private let topMargin: CGFloat

    /// The `inline` layout of `ha-logbook-entry`: a 10-point dot in a 28-point column, rows of 40.
    private static let dotSize: CGFloat = 10
    private static let dotColumnWidth: CGFloat = 28
    private static let rowHeight: CGFloat = 40
    /// `.node::before`, `.node::after`: 2 points wide, 9 from the dot's centre.
    private static let railWidth: CGFloat = 2
    private static let railGap: CGFloat = 9
    /// `.date { margin: var(--ha-space-2) 0 0; padding: var(--ha-space-2) ... 0 }`, and a little.
    private static let defaultTopMargin: CGFloat = 20

    /// - Parameters:
    ///   - emptyText: what is said when nothing happened.
    ///   - onOpen: a line was tapped: it leads to what the entry was caused by.
    public init(
        days: [HAMoreInfoLogbookDay],
        emptyText: String,
        onOpen: @escaping (HAMoreInfoLogbookEntry) -> Void
    ) {
        self.init(days: days, emptyText: emptyText, topMargin: Self.defaultTopMargin, onOpen: onOpen)
    }

    /// - Parameter topMargin: the space above the name of each day.
    init(
        days: [HAMoreInfoLogbookDay],
        emptyText: String,
        topMargin: CGFloat,
        onOpen: @escaping (HAMoreInfoLogbookEntry) -> Void
    ) {
        self.days = days
        self.emptyText = emptyText
        self.topMargin = topMargin
        self.onOpen = onOpen
    }

    public var body: some View {
        if days.isEmpty {
            Text(emptyText)
                .haFont(.system(size: 14))
                .haTextStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, topMargin)
        } else {
            VStack(alignment: .leading, spacing: .zero) {
                ForEach(days) { day in
                    Text(day.title)
                        .haFont(.system(size: 14, weight: .medium))
                        .padding(.top, topMargin)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(day.entries.enumerated()), id: \.element.id) { index, entry in
                        row(entry, isFirst: index == 0, isLast: index + 1 == day.entries.count)
                    }
                }
            }
        }
    }

    private func row(_ entry: HAMoreInfoLogbookEntry, isFirst: Bool, isLast: Bool) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Circle()
                .fill(entry.isUnavailable ? Color.clear : entry.color)
                .overlay(Circle().strokeBorder(entry.isUnavailable ? Color.haDisabled : .clear, lineWidth: 2))
                .frame(width: Self.dotSize, height: Self.dotSize)
                .frame(width: Self.dotColumnWidth)
            Text(entry.text)
                .haFont(.system(size: 14))
                .padding(.vertical, DesignSystem.Spaces.half)
            Spacer(minLength: DesignSystem.Spaces.one)
            if let cause = entry.cause {
                HALogbookCauseBadge(cause: cause, name: entry.causeName)
            }
            if let time = entry.time {
                Text(time)
                    .haFont(.system(size: 12))
                    .haTextStyle(.secondary)
                    .monospacedDigit()
            }
            // `ha-icon-next`: a row leads to what the entry was caused by.
            MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                .haTextStyle(.secondary)
                .accessibilityHidden(true)
        }
        .frame(minHeight: Self.rowHeight)
        // The rail that joins a day's entries, in two pieces that stop short of the dot.
        .background(alignment: .leading) {
            VStack(spacing: Self.railGap * 2) {
                Rectangle().fill(isFirst ? Color.clear : Color.haDivider)
                Rectangle().fill(isLast ? Color.clear : Color.haDivider)
            }
            .frame(width: Self.railWidth)
            .frame(width: Self.dotColumnWidth)
        }
        .fixedSize(horizontal: false, vertical: true)
        // A rule under every entry but the last of its day, from the text on.
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle()
                    .fill(Color.haDivider)
                    .frame(height: DesignSystem.Border.Width.default)
                    .padding(.leading, Self.dotColumnWidth + DesignSystem.Spaces.one)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onOpen(entry) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#Preview {
    HAMoreInfoLogbook(
        days: [
            HAMoreInfoLogbookDay(id: "today", title: "Today · December 17, 2026", entries: [
                HAMoreInfoLogbookEntry(
                    id: "1",
                    text: "Turned on",
                    color: .orange,
                    cause: .user(initials: "BP"),
                    causeName: "Bruno Pantaleão",
                    time: "9:41:07 AM"
                ),
                HAMoreInfoLogbookEntry(
                    id: "2",
                    text: "Turned off",
                    color: .gray,
                    cause: .icon(.robotIcon),
                    causeName: "Goodnight",
                    time: "12:02:30 AM"
                ),
            ]),
            HAMoreInfoLogbookDay(id: "yesterday", title: "Yesterday · December 16, 2026", entries: [
                HAMoreInfoLogbookEntry(id: "3", text: "Turned on", color: .orange, time: "6:15:00 PM"),
            ]),
        ],
        emptyText: "No activity found."
    ) { _ in }
        .padding()
}

extension HAMoreInfoLogbook: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-logbook" }
    public static var frontendComponentVersion: String { "2026-12-27" }
}
#endif
