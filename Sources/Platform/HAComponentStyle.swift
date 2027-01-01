import Foundation

/// Which look the components of a form are drawn in: the frontend's, or the system's. A screen says
/// it once, with `haComponentStyle(_:)`, and every component under it follows.
public enum HAComponentStyle: String, CaseIterable, Sendable {
    /// The frontend's look, which every component has by itself.
    case frontend
    /// The system's look, for a field standing on its own on a white page or card: each brings a gray
    /// background.
    case platform
    /// The system's look, for a field standing on its own on the gray page of an inset grouped list:
    /// each brings a white background (`haFormGround()`).
    case platformCard
    /// The system's look inside a `Form` or a `List`, whose rows bring the background. A component
    /// made of several choices is as many rows.
    case platformRow

    /// Whether the system's controls stand in for the frontend's.
    public var isPlatform: Bool {
        switch self {
        case .frontend: false
        case .platform, .platformCard, .platformRow: true
        }
    }
}
