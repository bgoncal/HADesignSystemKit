#if !os(watchOS)
import HAIconicKit
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

extension MaterialDesignIcons {
    /// The glyph's bitmap in a square of `size` points, empty when there is no square to draw it in.
    ///
    /// A glyph sized from the space around it is asked for at zero while SwiftUI measures, or when a
    /// card is too short for it, and UIKit aborts the app over a bitmap without a size.
    func glyphImage(size: CGFloat, color: UIColor) -> UIImage {
        guard size.isFinite, size > 0 else {
            return UIImage()
        }
        return image(ofSize: CGSize(width: size, height: size), color: color)
    }
}
#endif
