#if !os(watchOS)
import SwiftUI

/// What fetches the pictures of the Markdown drawn here. `nil` draws their alternative text.
struct HAMarkdownImageLoaderKey: EnvironmentKey {
    static let defaultValue: HAMarkdownImageLoader? = nil
}

public extension EnvironmentValues {
    /// What fetches the pictures ``HAMarkdownText`` shows under it. `nil`, which it is until set,
    /// leaves each picture as its alternative text.
    var haMarkdownImageLoader: HAMarkdownImageLoader? {
        get { self[HAMarkdownImageLoaderKey.self] }
        set { self[HAMarkdownImageLoaderKey.self] = newValue }
    }
}
#endif
