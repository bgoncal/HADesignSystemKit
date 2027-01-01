#if os(macOS)
import AppKit

/// What a colour of the map is resolved in: the map's colour scheme.
typealias HAMapTraits = NSAppearance
#elseif os(iOS)
import UIKit

/// What a colour of the map is resolved in: the map's colour scheme, and its theme where it has one.
typealias HAMapTraits = UITraitCollection
#endif
