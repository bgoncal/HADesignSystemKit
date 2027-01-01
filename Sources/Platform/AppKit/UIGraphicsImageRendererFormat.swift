#if os(macOS)
import AppKit

/// How a picture is drawn: at which scale, and whether it is opaque.
public final class UIGraphicsImageRendererFormat {
    public var scale = NSImage.defaultRenderingScale
    public var opaque = false

    public init() {}

    public static func `default`() -> UIGraphicsImageRendererFormat {
        UIGraphicsImageRendererFormat()
    }
}
#endif
