#if canImport(AppKit) && !canImport(UIKit)
import AppKit

extension NSAppearance {
    /// Whether it is a dark one, the high contrast and vibrant ones included.
    var haIsDark: Bool {
        bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
    }
}
#endif
