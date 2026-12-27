#if !os(watchOS)
import SwiftUI

/// What happened recently, newest first, under the day it happened on. The SwiftUI counterpart of
/// the frontend's `hui-logbook-card`, with the rows of its narrow `ha-logbook`.
public struct HALogbookCard: View {
    /// `ha-logbook { height: 385px }`: what is longer scrolls inside of the card.
    private static let maximumHeight: CGFloat = 385
    /// About what a day's title takes.
    private static let titleHeight: CGFloat = 40

    @Environment(\.haCardFillsHeight) private var fillsHeight

    private let title: String?
    private let days: [HALogbookListDay]
    private let layout: HALogbookCardLayout
    private let emptyMessage: String?
    private let linkLabel: String?
    private let onOpenLink: (() -> Void)?
    private let onSelect: (HALogbookListEntry) -> Void

    /// - Parameters:
    ///   - emptyMessage: Shown in place of the list when there is nothing to report, the frontend's
    ///     `no_logbook_entries_found`. A card with an empty body reads as broken.
    ///   - linkLabel: What the arrow beside the title is read out as.
    ///   - onOpenLink: What the title's arrow opens: everything that happened.
    ///   - onSelect: A row was tapped.
    public init(
        title: String? = nil,
        days: [HALogbookListDay],
        layout: HALogbookCardLayout,
        emptyMessage: String? = nil,
        linkLabel: String? = nil,
        onOpenLink: (() -> Void)? = nil,
        onSelect: @escaping (HALogbookListEntry) -> Void
    ) {
        self.title = title
        self.days = days
        self.layout = layout
        self.emptyMessage = emptyMessage
        self.linkLabel = linkLabel
        self.onOpenLink = onOpenLink
        self.onSelect = onSelect
    }

    public var body: some View {
        HACard {
            if let title {
                HACardLinkHeader(title: title, linkLabel: linkLabel, onOpenLink: onOpenLink)
            }
            if days.isEmpty {
                Text(emptyMessage ?? "")
                    .haFont(.system(size: 14))
                    .haTextStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(DesignSystem.Spaces.two)
            } else if fillsHeight || expectedHeight > Self.maximumHeight {
                ScrollView {
                    rows
                }
                .modify { view in
                    if #available(iOS 16.4, macOS 13.3, tvOS 16.4, *) {
                        view.scrollBounceBehavior(.basedOnSize)
                    } else {
                        view
                    }
                }
                .frame(height: fillsHeight ? nil : Self.maximumHeight)
            } else {
                rows
            }
        }
    }

    /// What the rows take, near enough to know whether they have to scroll.
    private var expectedHeight: CGFloat {
        let rowHeight: CGFloat = layout == .inline ? 40 : 60
        return days.reduce(0) { $0 + Self.titleHeight + CGFloat($1.entries.count) * rowHeight }
    }

    private var rows: some View {
        Group {
            switch layout {
            case .list:
                HALogbookList(days: days, isNarrow: true, onOpen: onSelect)
            case .inline:
                HAMoreInfoLogbook(
                    days: inlineDays,
                    emptyText: "",
                    topMargin: DesignSystem.Spaces.two
                ) { entry in
                    if let tapped = days.lazy.flatMap(\.entries).first(where: { $0.id == entry.id }) {
                        onSelect(tapped)
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
            }
        }
        .padding(.top, title == nil ? DesignSystem.Spaces.two : .zero)
        .padding(.bottom, DesignSystem.Spaces.two)
    }

    /// The same entries without the name of the one entity they are all about.
    private var inlineDays: [HAMoreInfoLogbookDay] {
        days.map { day in
            HAMoreInfoLogbookDay(id: day.id, title: day.title, entries: day.entries.map { entry in
                HAMoreInfoLogbookEntry(
                    id: entry.id,
                    text: entry.value ?? entry.subject,
                    color: entry.color,
                    cause: entry.cause?.badge,
                    causeName: entry.cause.map { $0.name ?? $0.phrase } ?? "",
                    time: entry.time,
                    isUnavailable: entry.isUnavailable
                )
            })
        }
    }
}

private let sampleDays = [
    HALogbookListDay(id: "today", title: "Today · August 29, 2026", entries: [
        HALogbookListEntry(
            id: "1",
            subject: "Kitchen light",
            value: "On",
            context: "Kitchen ▸ Ceiling",
            cause: .init(phrase: "By Bruno", badge: .user(initials: "B")),
            time: "9:41:07 AM",
            color: .orange
        ),
        HALogbookListEntry(
            id: "2",
            subject: "Kitchen light",
            value: "Unavailable",
            context: "Kitchen ▸ Ceiling",
            time: "9:30:12 AM",
            color: .gray,
            isUnavailable: true
        ),
    ]),
]

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HALogbookCard(title: "Activity", days: sampleDays, layout: .list) { _ in }
        HALogbookCard(title: "Activity", days: sampleDays, layout: .inline) { _ in }
        HALogbookCard(
            title: "Activity",
            days: [],
            layout: .list,
            emptyMessage: "No logbook entries found."
        ) { _ in }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HALogbookCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-logbook-card" }
    public static var frontendComponentVersion: String { "2026-12-27" }
}

#endif
