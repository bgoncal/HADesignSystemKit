#if !os(watchOS)
import SwiftUI

/// What ``HAWeatherForecastCard`` makes room for, by its own size rather than the screen's: the
/// frontend's `sizeController`.
enum HAWeatherForecastCardWidth: Comparable {
    /// Everything under each other.
    case tiny
    /// Without the name and the attribute.
    case veryNarrow
    /// With a smaller icon and smaller texts.
    case narrow
    case regular

    init(_ width: CGFloat) {
        switch width {
        // Not measured yet.
        case ...0: self = .regular
        case ..<180: self = .tiny
        case ..<300: self = .veryNarrow
        case ..<375: self = .narrow
        default: self = .regular
        }
    }
}

struct HAWeatherForecastCardSize: Equatable {
    var width: HAWeatherForecastCardWidth
    /// Whether the card is lower than the large layout needs, as it is wherever its height is its
    /// own: only a grid gives it more.
    var isShort: Bool

    /// The height below which the frontend calls the card short.
    private static let tallHeight: CGFloat = 235

    /// - Parameter fillsHeight: whether the height is the grid's and not the card's own.
    init(_ size: CGSize = .zero, fillsHeight: Bool = false) {
        self.width = HAWeatherForecastCardWidth(size.width)
        self.isShort = !fillsHeight || size.height < Self.tallHeight
    }

    var iconSize: CGFloat {
        if isShort || width == .tiny {
            return 48
        }
        return width < .regular ? 52 : 64
    }

    /// Of the state and of the temperature.
    var stateFont: HAFont {
        if isShort {
            return .cardHeader
        }
        return width < .regular ? .title3 : .title
    }

    var unitFont: HAFont {
        width < .regular ? .callout : .cardHeader
    }

    var forecastSpacing: CGFloat {
        if width == .tiny {
            return DesignSystem.Spaces.one
        }
        return isShort ? DesignSystem.Spaces.oneAndHalf : DesignSystem.Spaces.two
    }

    var forecastIconSize: CGFloat { isShort ? 32 : 40 }
    var forecastIconPadding: CGFloat { isShort ? DesignSystem.Spaces.half : 6 }
}
#endif
