#if os(macOS)
import AppKit
import HAIconicKit
#else
import UIKit
#endif

public extension UIColor {
    /// The color's sRGB components, resolved against the current appearance. Nil for a color that has none
    /// to read, such as a pattern color.
    var rgbaComponents: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)? {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
        return (red, green, blue, alpha)
    }

    #if !os(watchOS)
    /// A color that follows the light or dark appearance of wherever it is drawn.
    static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        #if os(macOS)
        return NSColor(name: nil) { appearance in
            appearance.haIsDark ? dark : light
        }
        #else
        return UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        }
        #endif
    }
    #endif
}
