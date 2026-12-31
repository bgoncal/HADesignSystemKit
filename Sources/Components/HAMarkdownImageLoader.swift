#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// Fetches the pictures Markdown shows. ``HAMarkdownText`` has none of its own: where an address
/// leads, and what may be sent along to get there, is for whoever shows the text to say.
///
/// Set it with `environment(\.haMarkdownImageLoader, …)`. Without one a picture is its alternative
/// text.
public struct HAMarkdownImageLoader {
    private let cached: (String) -> UIImage?
    private let load: @Sendable (String) async -> UIImage?

    /// - Parameters:
    ///   - cached: a picture already at hand, by its address as written. It is shown at once, so a
    ///     row scrolled back into view does not start over.
    ///   - load: fetches a picture by its address as written: an address of its own, or a path on
    ///     the server the text came from. `nil` when it cannot be had.
    public init(
        cached: @escaping (_ source: String) -> UIImage? = { _ in nil },
        load: @escaping @Sendable (_ source: String) async -> UIImage?
    ) {
        self.cached = cached
        self.load = load
    }

    /// The picture at an address, when it is already at hand.
    public func cachedImage(at source: String) -> UIImage? {
        cached(source)
    }

    /// Fetches the picture at an address. `nil` when it cannot be had.
    public func image(at source: String) async -> UIImage? {
        await load(source)
    }
}
#endif
