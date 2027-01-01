#if canImport(AppKit) && !canImport(UIKit)
import AppKit

public typealias UIBezierPath = NSBezierPath

public func UIRectFill(_ rect: CGRect) {
    rect.fill()
}

public extension CGRect {
    func inset(by insets: NSEdgeInsets) -> CGRect {
        CGRect(
            x: origin.x + insets.left,
            y: origin.y + insets.top,
            width: size.width - insets.left - insets.right,
            height: size.height - insets.top - insets.bottom
        )
    }
}

public extension NSFont {
    static var familyNames: [String] { NSFontManager.shared.availableFontFamilies }

    static func preferredFont(forTextStyle style: NSFont.TextStyle) -> NSFont {
        preferredFont(forTextStyle: style, options: [:])
    }
}
#endif
