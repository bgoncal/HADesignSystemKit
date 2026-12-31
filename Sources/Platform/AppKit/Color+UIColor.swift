#if canImport(AppKit) && !canImport(UIKit)
import AppKit
import SwiftUI

public extension Color {
    /// SwiftUI's name for this on iOS, so that one source builds on both.
    init(uiColor: NSColor) {
        self.init(nsColor: uiColor)
    }
}
#endif
