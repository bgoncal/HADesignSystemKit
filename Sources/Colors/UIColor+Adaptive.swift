#if !os(watchOS)
#if canImport(UIKit)
import UIKit
#else
import AppKit
import HAIconicKit
#endif

extension UIColor {
    /// One color in light mode and another in dark.
    static func haAdaptive(light: UIColor, dark: UIColor) -> UIColor {
        #if canImport(UIKit)
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
        #else
        NSColor(name: nil) { $0.haIsDark ? dark : light }
        #endif
    }
}
#endif
