import Foundation

/// A picture in Markdown: `![alt](address)`, on its own or as what a link shows
/// (`[![alt](address)](link)`).
public struct HAMarkdownImage: Equatable, Sendable {
    /// Where the picture is, as written: an address of its own, or a path on the Home Assistant
    /// server the text came from.
    public let source: String
    /// What is read in its place, and shown when the picture cannot be.
    public let alt: String
    /// Where a tap on it leads, when it is what a link shows.
    public let link: String?

    public init(source: String, alt: String = "", link: String? = nil) {
        self.source = source
        self.alt = alt
        self.link = link
    }
}
