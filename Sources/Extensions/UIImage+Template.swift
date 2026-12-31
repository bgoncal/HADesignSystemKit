#if !os(watchOS)
#if canImport(UIKit)
import UIKit
#else
import AppKit
import HAIconicKit
#endif

extension UIImage {
    /// The image as a template: drawn in the tint of where it is shown.
    func haTemplate() -> UIImage {
        #if canImport(UIKit)
        return withRenderingMode(.alwaysTemplate)
        #else
        guard let template = copy() as? NSImage else { return self }
        template.isTemplate = true
        return template
        #endif
    }

    /// An image with as many pixels to a point as the scale says.
    static func haPixels(_ image: CGImage, scale: CGFloat = 1) -> UIImage {
        #if canImport(UIKit)
        UIImage(cgImage: image, scale: scale, orientation: .up)
        #else
        NSImage(
            cgImage: image,
            size: CGSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale)
        )
        #endif
    }
}
#endif
