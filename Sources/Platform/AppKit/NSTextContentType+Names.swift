#if os(macOS)
import AppKit

/// What the system may fill a field with. AppKit has these names from macOS 14 on; before, they are
/// words it does not know and leaves alone.
public extension NSTextContentType {
    static var name: NSTextContentType { .init(rawValue: "name") }
    static var newPassword: NSTextContentType { .init(rawValue: "new-password") }
    static var URL: NSTextContentType { .init(rawValue: "url") }
    static var emailAddress: NSTextContentType { .init(rawValue: "email") }
    static var telephoneNumber: NSTextContentType { .init(rawValue: "tel") }
}
#endif
