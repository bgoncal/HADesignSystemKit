#if canImport(AppKit) && !canImport(UIKit)
import AppKit
import SwiftUI

public extension Image {
    /// SwiftUI's name for this on iOS, so that one source builds on both.
    init(uiImage: NSImage) {
        self.init(nsImage: uiImage)
    }
}
#endif
