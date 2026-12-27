#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// The colour a theme gives one kind of text, such as the title of a card.
@MainActor
struct HATextVariableTests {
    private static let red = HAThemeRGBA(red: 255, green: 0, blue: 0)

    /// The colour in the middle of a square drawn in the text's colour.
    private static func drawn(_ variable: HATextVariable, own: Set<String>) throws -> [UInt8] {
        let palette = HAThemePalette(
            id: "text",
            light: [HATextVariable.cardHeader.rawValue: red],
            dark: [:],
            lightOwn: own
        )
        let renderer = ImageRenderer(
            content: Rectangle()
                .frame(width: 4, height: 4)
                .haTextColor(variable)
                .foregroundStyle(Color(HAThemeRGBA(red: 0, green: 0, blue: 255)))
                .environment(\.haThemePalette, palette)
                .environment(\.colorScheme, .light)
        )
        let image = try #require(renderer.cgImage)
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = try #require(CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return pixel
    }

    @Test func aThemesOwnColourWinsOverTheTextsUsualOne() throws {
        let pixel = try Self.drawn(.cardHeader, own: [HATextVariable.cardHeader.rawValue])
        #expect(pixel[0] > 200 && pixel[2] < 60)
    }

    @Test func otherwiseTheTextKeepsItsUsualColour() throws {
        for (variable, own) in [
            (HATextVariable.cardHeader, Set<String>()),
            (.headingCardTitle, [HATextVariable.cardHeader.rawValue]),
        ] {
            let pixel = try Self.drawn(variable, own: own)
            #expect(pixel[0] < 60 && pixel[2] > 200)
        }
    }
}
#endif
