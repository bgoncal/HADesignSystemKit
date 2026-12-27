#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// The colours of a switch: a theme's own where it has them, else the ones the frontend falls back to.
///
/// Only the trait is set here, never `HAThemeStore.current`, which the gallery snapshots depend on.
struct HASwitchPartTests {
    private static let own = HAThemeRGBA(red: 10, green: 20, blue: 30, alpha: 0.5)

    @available(iOS 17.0, *)
    private static func channels(_ color: Color, palette: HAThemePalette?) throws -> [Double] {
        let traits = UITraitCollection { traits in
            traits.userInterfaceStyle = .light
            traits[HAThemePaletteTrait.self] = palette
        }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        try #require(UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha))
        return [red * 255, green * 255, blue * 255, alpha * 100].map { Double($0).rounded() }
    }

    @Test func variablesAreTheFrontends() {
        #expect(HASwitchPart.allCases.map { $0.variable(isOn: false) } == [
            "ha-switch-background-color",
            "ha-switch-border-color",
            "ha-switch-thumb-background-color",
            "ha-switch-thumb-border-color",
        ])
        #expect(HASwitchPart.allCases.map { $0.variable(isOn: true) } == [
            "ha-switch-checked-background-color",
            "ha-switch-checked-border-color",
            "ha-switch-checked-thumb-background-color",
            "ha-switch-checked-thumb-border-color",
        ])
    }

    @available(iOS 17.0, *)
    @Test(arguments: HASwitchPart.allCases, [true, false])
    func aThemesColourIsDrawn(part: HASwitchPart, isOn: Bool) throws {
        let palette = HAThemePalette(id: "switch", light: [part.variable(isOn: isOn): Self.own], dark: [:])
        #expect(try Self.channels(part.color(isOn: isOn), palette: palette) == [10, 20, 30, 50])
        // The other state keeps its own.
        #expect(try Self.channels(part.color(isOn: !isOn), palette: palette) != [10, 20, 30, 50])
    }

    @available(iOS 17.0, *)
    @Test func withoutAThemeTheFrontendsFallbacksAreDrawn() throws {
        let expected: [(HASwitchPart, on: Color, off: Color)] = [
            (.track, on: .haPrimaryNormalFill, off: .haDisabledQuietFill),
            (.trackBorder, on: .haBorderPrimaryLoud, off: .haBorderNeutralNormal),
            (.thumb, on: .haOnPrimaryNormal, off: .haOnNeutralNormal),
            (.thumbBorder, on: .haOnPrimaryNormal, off: .haOnNeutralNormal),
        ]
        for (part, on, off) in expected {
            #expect(try Self.channels(part.color(isOn: true), palette: nil) == Self.channels(on, palette: nil))
            #expect(try Self.channels(part.color(isOn: false), palette: nil) == Self.channels(off, palette: nil))
        }
    }
}
#endif
