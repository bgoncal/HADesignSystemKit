#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// The colours of a graph's lines, by their place.
struct HAGraphColorTests {
    /// A theme that sets the first line's colour, and one of the frontend's own.
    private static let palette = HAThemePalette(
        id: "graph",
        light: [
            "graph-color-1": HAThemeRGBA(red: 136, green: 57, blue: 239),
            "color-3": HAThemeRGBA(red: 1, green: 2, blue: 3),
        ],
        dark: [:]
    )

    @available(iOS 17.0, *)
    private static func hex(_ color: Color, palette: HAThemePalette?) -> [Int] {
        let traits = UITraitCollection { traits in
            traits.userInterfaceStyle = .light
            traits[HAThemePaletteTrait.self] = palette
        }
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue].map { Int(($0 * 255).rounded()) }
    }

    @available(iOS 17.0, *)
    @Test func aThemeColoursTheLinesItNames() {
        #expect(Self.hex(.haGraph(0), palette: Self.palette) == [136, 57, 239])
        #expect(Self.hex(.haGraph(2), palette: Self.palette) == [1, 2, 3])
        #expect(
            Self.hex(.haGraph(1), palette: Self.palette) == Self.hex(FrontendColors.color2.color, palette: nil)
        )
    }

    /// The frontend's colours start over after the last one, but a theme's do not.
    @available(iOS 17.0, *)
    @Test func theColoursStartOver() {
        #expect(Self.hex(.haGraph(53), palette: nil) == Self.hex(FrontendColors.color54.color, palette: nil))
        #expect(
            Self.hex(.haGraph(54), palette: Self.palette) == Self.hex(FrontendColors.color1.color, palette: nil)
        )
    }

    @available(iOS 17.0, *)
    @Test func aPlaceBeforeTheFirstIsTheFirst() {
        #expect(Self.hex(.haGraph(-1), palette: nil) == Self.hex(FrontendColors.color1.color, palette: nil))
    }
}
#endif
