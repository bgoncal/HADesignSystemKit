#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// Rendered Markdown. The SwiftUI counterpart of the frontend's `ha-markdown` and the
/// `ha-markdown-element` inside it.
///
/// Block structure comes from ``HAMarkdownParser``; the inline syntax within each block is left to
/// `AttributedString`'s Markdown parser, which handles emphasis, code spans and links well. That
/// split is the whole point — Foundation drops headings, bullets and fences, and this puts them
/// back.
///
/// Its blocks are set where `multilineTextAlignment(_:)` says, as the frontend's follow
/// `text-align`: centred in the header of a view, leading anywhere else.
///
/// A picture is fetched by the `haMarkdownImageLoader` of the environment, and is its alternative
/// text without one. The text can be selected and copied, as the frontend's can, where
/// `textSelection(.enabled)` says so.
public struct HAMarkdownText: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.multilineTextAlignment) private var textAlignment
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    /// Indent per nesting level in a list, matching the step the frontend's `ul` gets from its
    /// default padding.
    /// The room a browser leaves beside a list for its markers (`padding-inline-start: 40px`).
    private static let listIndent: CGFloat = 40
    private static let markerSpacing = DesignSystem.Spaces.one

    private let blocks: [HAMarkdownBlock]

    public init(_ markdown: String) {
        self.blocks = HAMarkdownParser.parse(markdown)
    }

    /// Renders blocks that have already been parsed, for a caller that keeps them around rather
    /// than re-parsing on every body evaluation.
    public init(blocks: [HAMarkdownBlock]) {
        self.blocks = blocks
    }

    public var body: some View {
        VStack(alignment: alignment.horizontal, spacing: DesignSystem.Spaces.one) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
        .frame(maxWidth: .infinity, alignment: alignment)
    }

    private var alignment: Alignment {
        switch textAlignment {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    @ViewBuilder
    private func view(for block: HAMarkdownBlock) -> some View {
        switch block {
        case let .heading(level, text):
            Text(inline(text))
                // Bold, as a browser draws every heading and `ha-markdown` restates for `h2`.
                .haFont(Self.headingFont(level: level).weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
        case let .paragraph(text):
            Text(inline(text))
                .haFont(.body)
                .fixedSize(horizontal: false, vertical: true)
        case let .list(ordered, items):
            list(ordered: ordered, items: items)
        case let .codeBlock(_, code):
            codeBlock(code)
        case let .quote(lines):
            quote(lines)
        case .rule:
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
        case let .table(headers, rows):
            table(headers: headers, rows: rows)
        case let .image(image):
            HAMarkdownImageView(image: image)
        }
    }

    // MARK: - Blocks

    private func list(ordered: Bool, items: [HAMarkdownListItem]) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: Self.markerSpacing) {
                    // Numbered from the item's own marker and counted within its own level, so a
                    // bullet nested under "1." stays a bullet and the next numbered item is "2.".
                    marker(for: item, position: Self.number(of: item, at: index, in: items))
                    Text(inline(item.text))
                        .haFont(.body)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: .zero)
                }
                .padding(.leading, CGFloat(item.indent) * Self.listIndent)
            }
        }
    }

    /// An ordered item's number comes from its own marker, so a list written `5.`, `6.` reads that
    /// way rather than being renumbered from one.
    ///
    /// Items are only counted when the source repeats the same ordinal — the common `1.`, `1.`, `1.`
    /// shorthand, which GFM renumbers. Counting is per indent level, so a nested bullet never pushes
    /// its parent's numbering along.
    static func number(of item: HAMarkdownListItem, at index: Int, in items: [HAMarkdownListItem]) -> Int {
        guard let number = item.number else {
            return 0
        }
        var repeats = 0
        for earlier in items[..<index].reversed() {
            if earlier.indent < item.indent {
                break
            }
            if earlier.indent == item.indent, earlier.number == number {
                repeats += 1
            }
        }
        return number + repeats
    }

    @ViewBuilder
    private func marker(for item: HAMarkdownListItem, position: Int) -> some View {
        let ordered = item.ordered
        if let checked = item.checked {
            // A GFM task list renders as checkboxes rather than bullets, and they are not
            // interactive here for the same reason they are not in the frontend: the source of
            // truth is the Markdown, which this only displays.
            MaterialDesignIconsImage(
                icon: checked ? .checkboxMarkedOutlineIcon : .checkboxBlankOutlineIcon,
                size: 16
            )
            .haTextStyle(.secondary, unless: checked ? Color.haPrimary : nil)
            // In the text's place, with no marker before it (`list-style: none`).
            .padding(.leading, Self.listIndent)
        } else if ordered {
            Text("\(position).")
                .haFont(.body)
                .haThemedText()
                .monospacedDigit()
                .frame(minWidth: Self.listIndent - Self.markerSpacing, alignment: .trailing)
        } else {
            Text("•")
                .haFont(.body)
                .haThemedText()
                .frame(minWidth: Self.listIndent - Self.markerSpacing, alignment: .trailing)
        }
    }

    private func codeBlock(_ code: String) -> some View {
        Text(code)
            .haFont(.system(.footnote, design: .monospaced))
            .haTextColor(.markdownCode)
            // Without this the whole block collapses to a single truncated line: text answers a
            // short height proposal by dropping to one line, and `sizeThatFits` offers exactly that.
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignSystem.Spaces.one)
            .background(Color(UIColor.haThemed(
                HAMarkdownCodeColors.backgroundVariable,
                fallback: UIColor(Color.haNeutralQuietFill)
            )))
            .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.half)))
    }

    private func quote(_ lines: [String]) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
            // The bar down the left is how a `blockquote` reads in the frontend's stylesheet.
            Rectangle()
                .fill(Color.haDivider)
                .frame(width: 3)
            Text(inline(lines.joined(separator: " ")))
                .haFont(.body)
                .haSecondaryText()
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: .zero)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func table(headers: [String], rows: [[String]]) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            tableRow(headers, isHeader: true)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                Rectangle()
                    .fill(Color.haDivider)
                    .frame(height: DesignSystem.Border.Width.default)
                tableRow(row, isHeader: false)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.half))
                .strokeBorder(Color.haDivider, lineWidth: DesignSystem.Border.Width.default)
        }
    }

    private func tableRow(_ cells: [String], isHeader: Bool) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                Text(inline(cell))
                    .haFont(.body)
                    .fontWeight(isHeader ? .semibold : .regular)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(DesignSystem.Spaces.one)
        .background(isHeader ? Color.haNeutralQuietFill : Color.clear)
    }

    // MARK: - Inline

    /// Emphasis, code spans and links, via Foundation. Falls back to the raw text when the inline
    /// Markdown will not parse, so a stray bracket still reads as what the author wrote rather than
    /// making the line vanish.
    private func inline(_ text: String) -> AttributedString {
        let inline = (try? AttributedString(
            markdown: text,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        )) ?? AttributedString(text)
        return HAMarkdownCodeColors(palette: palette ?? HAThemeStore.current, isDark: colorScheme == .dark)
            .applied(to: inline)
    }

    private static func headingFont(level: Int) -> HAFont {
        switch level {
        case 1: .title
        case 2: .title2
        case 3: .title3
        case 4: .headline
        case 5: .subheadline
        // The frontend keeps shrinking to h6, which ends up below body size. Collapsing 5 and 6
        // into one size would lose the only thing that tells them apart.
        default: .footnote
        }
    }
}

#Preview {
    ScrollView {
        HAMarkdownText(
            """
            # Good morning

            The **kitchen** light is on and the _hallway_ is off.

            ## Today

            - [x] Coffee
            - [ ] Water the plants
              - Ferns first

            1. Unlock the door
            2. Disarm the alarm

            > The garage has been open for 2 hours.

            ```yaml
            trigger:
              platform: state
            ```

            | Room | State |
            | --- | --- |
            | Kitchen | On |
            | Hallway | Off |

            ---

            Check `sensor.power` for details.
            """
        )
        .padding()
    }
}

extension HAMarkdownText: FrontendComponent {
    public static var frontendComponentName: String { "ha-markdown" }
    public static var frontendComponentVersion: String { "2026-12-27" }
}

#endif
