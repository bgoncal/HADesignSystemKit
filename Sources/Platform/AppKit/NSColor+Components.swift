#if canImport(AppKit) && !canImport(UIKit)
import AppKit

public extension NSColor {
    /// Reads the components as `UIColor` does, in sRGB, saying whether there are any. AppKit's own
    /// `getRed` returns nothing, and raises for a color that is not in an RGB space, as the system's are.
    func getRed(
        _ red: UnsafeMutablePointer<CGFloat>?,
        green: UnsafeMutablePointer<CGFloat>?,
        blue: UnsafeMutablePointer<CGFloat>?,
        alpha: UnsafeMutablePointer<CGFloat>?
    ) -> Bool {
        guard let color = usingColorSpace(.extendedSRGB) else { return false }
        red?.pointee = color.redComponent
        green?.pointee = color.greenComponent
        blue?.pointee = color.blueComponent
        alpha?.pointee = color.alphaComponent
        return true
    }
}
#endif
