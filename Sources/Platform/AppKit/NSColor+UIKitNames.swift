#if canImport(AppKit) && !canImport(UIKit)
import AppKit

/// iOS's system colors that AppKit has under another name, or not at all. Those it lacks have iOS's own
/// values, light and dark.
public extension NSColor {
    static var label: NSColor { .labelColor }
    static var secondaryLabel: NSColor { .secondaryLabelColor }
    static var tertiaryLabel: NSColor { .tertiaryLabelColor }
    static var quaternaryLabel: NSColor { .quaternaryLabelColor }
    static var placeholderText: NSColor { .placeholderTextColor }
    static var separator: NSColor { .separatorColor }
    static var opaqueSeparator: NSColor { .gridColor }
    static var link: NSColor { .linkColor }

    /// The page is the window; what sits on it is lighter than the window in the dark and white in the
    /// light, as a grouped form's cards are, so a card does not vanish into the page.
    static var systemBackground: NSColor { .windowBackgroundColor }
    static let secondarySystemBackground = NSColor(light: (255, 255, 255), dark: (50, 50, 52))
    static let tertiarySystemBackground = NSColor(light: (245, 245, 247), dark: (64, 64, 66))
    static var systemGroupedBackground: NSColor { .windowBackgroundColor }
    static var secondarySystemGroupedBackground: NSColor { secondarySystemBackground }
    static var tertiarySystemGroupedBackground: NSColor { tertiarySystemBackground }

    static let systemGray2 = NSColor(light: (174, 174, 178), dark: (99, 99, 102))
    static let systemGray3 = NSColor(light: (199, 199, 204), dark: (72, 72, 74))
    static let systemGray4 = NSColor(light: (209, 209, 214), dark: (58, 58, 60))
    static let systemGray5 = NSColor(light: (229, 229, 234), dark: (44, 44, 46))
    static let systemGray6 = NSColor(light: (242, 242, 247), dark: (28, 28, 30))
}

/// AppKit has these from macOS 14 on.
public extension NSColor {
    static let systemFill = NSColor(light: (120, 120, 128), dark: (120, 120, 128), alpha: (0.2, 0.36))
    static let secondarySystemFill = NSColor(light: (120, 120, 128), dark: (120, 120, 128), alpha: (0.16, 0.32))
    static let tertiarySystemFill = NSColor(light: (118, 118, 128), dark: (118, 118, 128), alpha: (0.12, 0.24))
    static let quaternarySystemFill = NSColor(light: (116, 116, 128), dark: (118, 118, 128), alpha: (0.08, 0.18))

    internal typealias Components = (red: CGFloat, green: CGFloat, blue: CGFloat)

    /// A color of two values from 0 to 255, following the appearance it is drawn in.
    internal convenience init(light: Components, dark: Components, alpha: (light: CGFloat, dark: CGFloat) = (
        1,
        1
    )) {
        self.init(name: nil) { appearance in
            let isDark = appearance.haIsDark
            let color = isDark ? dark : light
            return NSColor(
                srgbRed: color.red / 255,
                green: color.green / 255,
                blue: color.blue / 255,
                alpha: isDark ? alpha.dark : alpha.light
            )
        }
    }
}
#endif
