#if !os(watchOS)
import SwiftUI

/// What a theme sets for the code within a line of Markdown. Without a theme's own colours the code
/// is only told apart by its typeface.
struct HAMarkdownCodeColors {
    static let backgroundVariable = "markdown-code-background-color"

    let text: Color?
    let background: Color?

    init(palette: HAThemePalette?, isDark: Bool) {
        self.text = palette?.ownColor(HATextVariable.markdownCode.rawValue, isDark: isDark).map { Color($0) }
        self.background = palette?.ownColor(Self.backgroundVariable, isDark: isDark).map { Color($0) }
    }

    func applied(to markdown: AttributedString) -> AttributedString {
        guard text != nil || background != nil else {
            return markdown
        }
        var coloured = markdown
        for run in markdown.runs where run.inlinePresentationIntent?.contains(.code) == true {
            if let text {
                coloured[run.range].foregroundColor = text
            }
            if let background {
                coloured[run.range].backgroundColor = background
            }
        }
        return coloured
    }
}
#endif
