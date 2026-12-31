#if canImport(AppKit) && !canImport(UIKit)
import AppKit

extension NSFont {
    /// The height of a line, as `UIFont` says it.
    var lineHeight: CGFloat {
        ascender - descender + leading
    }
}
#endif
