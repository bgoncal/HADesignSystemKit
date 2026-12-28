#if !os(watchOS)
import SwiftUI

extension EnvironmentValues {
    /// Called with the component whose button was tapped in the gallery. Set by
    /// ``ComponentsLibraryView``; `nil` when its host does not follow the taps.
    @Entry var onGalleryButtonTap: ((DesignSystemComponent) -> Void)?
}
#endif
