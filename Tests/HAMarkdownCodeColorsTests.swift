#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing

/// The colours a theme gives the code within a line of Markdown.
struct HAMarkdownCodeColorsTests {
    private static let amber = HAThemeRGBA(red: 255, green: 153, blue: 0)
    private static let violet = HAThemeRGBA(red: 153, green: 102, blue: 204)
    private static let colors = [
        "markdown-code-text-color": amber,
        "markdown-code-background-color": violet,
    ]

    private static func line() throws -> AttributedString {
        try AttributedString(markdown: "Check `sensor.power` now")
    }

    @Test func onlyTheCodeIsColoured() throws {
        let palette = HAThemePalette(id: "code", light: Self.colors, dark: [:], lightOwn: Set(Self.colors.keys))
        let line = try HAMarkdownCodeColors(palette: palette, isDark: false).applied(to: Self.line())
        for run in line.runs {
            let isCode = String(line[run.range].characters) == "sensor.power"
            #expect(run.foregroundColor == (isCode ? Color(Self.amber) : nil))
            #expect(run.backgroundColor == (isCode ? Color(Self.violet) : nil))
        }
        #expect(line.runs.count == 3)
    }

    /// The default theme's palette has these colours too, which the text is not to change for.
    @Test func withoutAThemesOwnColoursTheLineStaysAsItIs() throws {
        let line = try Self.line()
        let defaults = HAThemePalette(id: "default", light: Self.colors, dark: Self.colors)
        #expect(HAMarkdownCodeColors(palette: defaults, isDark: false).applied(to: line) == line)
        #expect(HAMarkdownCodeColors(palette: nil, isDark: true).applied(to: line) == line)
    }
}
#endif
