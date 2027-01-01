#if canImport(AppKit) && !canImport(UIKit)
import AppKit

/// What `UIImage` does that `NSImage` does under another name, or not at all.
public extension NSImage {
    enum RenderingMode {
        case automatic
        case alwaysOriginal
        case alwaysTemplate
    }

    /// The scale bitmaps are rendered at: the densest screen attached, so an image stays sharp when its
    /// window moves between screens of different densities.
    static var defaultRenderingScale: CGFloat {
        NSScreen.screens.map(\.backingScaleFactor).max() ?? 2
    }

    var scale: CGFloat {
        guard let representation = representations.first, size.width > 0 else { return 1 }
        return CGFloat(representation.pixelsWide) / size.width
    }

    var cgImage: CGImage? {
        cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    convenience init(cgImage: CGImage) {
        self.init(cgImage: cgImage, size: .zero)
    }

    convenience init?(systemName: String) {
        self.init(systemSymbolName: systemName, accessibilityDescription: nil)
    }

    func withRenderingMode(_ renderingMode: RenderingMode) -> NSImage {
        guard let copy = copy() as? NSImage else { return self }
        switch renderingMode {
        case .automatic: break
        case .alwaysOriginal: copy.isTemplate = false
        case .alwaysTemplate: copy.isTemplate = true
        }
        return copy
    }

    func pngData() -> Data? {
        bitmapRepresentation?.representation(using: .png, properties: [:])
    }

    func jpegData(compressionQuality: CGFloat) -> Data? {
        bitmapRepresentation?.representation(using: .jpeg, properties: [.compressionFactor: compressionQuality])
    }

    /// The image drawn once at a smaller size, so that showing it costs no more than it has to.
    func byPreparingThumbnail(ofSize size: CGSize) async -> NSImage? {
        guard size.width > 0, size.height > 0 else { return nil }
        return UIGraphicsImageRenderer(size: size, scale: 1).image { _ in
            draw(
                in: CGRect(origin: .zero, size: size),
                from: .zero,
                operation: .copy,
                fraction: 1,
                respectFlipped: true,
                hints: nil
            )
        }
    }

    /// AppKit decodes an image as it draws it, and keeps it: there is nothing to prepare.
    func byPreparingForDisplay() async -> NSImage? {
        self
    }

    private var bitmapRepresentation: NSBitmapImageRep? {
        if let bitmap = representations.compactMap({ $0 as? NSBitmapImageRep }).first {
            return bitmap
        }
        guard let cgImage else { return nil }
        return NSBitmapImageRep(cgImage: cgImage)
    }
}
#endif
