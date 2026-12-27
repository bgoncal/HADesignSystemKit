/// The frontend's colour variables for one kind of text, which a theme can set apart from the rest
/// of its text.
public enum HATextVariable: String, CaseIterable, Sendable {
    /// The title at the top of a card.
    case cardHeader = "ha-card-header-color"
    /// A heading between the cards of a dashboard.
    case headingCardTitle = "ha-heading-card-title-color"
    /// The smaller heading between the cards of a dashboard.
    case headingCardSubtitle = "ha-heading-card-subtitle-color"
    /// Code in a Markdown text.
    case markdownCode = "markdown-code-text-color"
}
