#if os(macOS)
import SwiftUI

public extension ButtonBorderShape {
    /// SwiftUI has it from macOS 14 on. The Mac's own shape, which is a capsule where the system draws them.
    static var capsule: ButtonBorderShape { .automatic }
}
#endif
