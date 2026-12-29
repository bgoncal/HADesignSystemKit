@testable import HADesignSystemKit
import SwiftUI
import Testing

/// While a widget reloads, what it says is hidden behind placeholders of the same size, and what
/// stays true meanwhile is not.
@MainActor
struct WidgetReloadingValueTests {
    /// Two values of one size have to look the same as placeholders, and different as values.
    @Test func thePlaceholderDoesNotTellTheValue() throws {
        #expect(try difference(value("18"), value("81"), reloading: true) <= Self.invisible)
        #expect(try difference(value("18"), value("81"), reloading: false) > Self.obvious)
    }

    @Test func aTileKeepsItsNameAndHidesItsState() throws {
        #expect(try difference(tile(state: "On 18"), tile(state: "On 81"), reloading: true) <= Self.invisible)
        #expect(try difference(tile(state: "On 18"), tile(state: "On 81"), reloading: false) > Self.obvious)
        #expect(
            try difference(tile(name: "Lamp", state: "On"), tile(name: "Fan", state: "On"), reloading: true)
                > Self.obvious
        )
    }

    /// The toggle around a widget is what puts it in that state.
    @Test(arguments: [false, true])
    func theToggleStyleTurnsTheValuesIntoPlaceholders(isOn: Bool) throws {
        let widget = Toggle(isOn: .constant(isOn)) { value("18") }.toggleStyle(WidgetReloadToggleStyle())

        let drawn = try pixels(of: widget, reloading: false)
        #expect(try drawn == pixels(of: value("18"), reloading: isOn))
        #expect(try drawn != pixels(of: value("18"), reloading: !isOn))
    }

    /// The hidden value is still drawn, for it to roll to the next one, so a pixel may be one step off.
    private static let invisible = 1
    private static let obvious = 50

    private func value(_ text: String) -> some View {
        Text(verbatim: text).font(.system(size: 20).monospacedDigit()).widgetReloadingValue()
    }

    private func tile(name: String = "Lamp", state: String) -> some View {
        WidgetTileView(
            model: .init(id: "light", title: name, subtitle: state, icon: .lightbulbIcon),
            sizeStyle: .single,
            family: .systemSmall,
            kind: .button
        )
        .monospacedDigit()
        .frame(width: 160, height: 160)
    }

    /// The largest difference between two views of one size, in steps of an 8-bit colour channel.
    private func difference(_ first: some View, _ second: some View, reloading: Bool) throws -> Int {
        let first = try pixels(of: first, reloading: reloading)
        let second = try pixels(of: second, reloading: reloading)
        try #require(first.count == second.count)
        return zip(first, second).map { abs(Int($0) - Int($1)) }.max() ?? 0
    }

    private func pixels(of view: some View, reloading: Bool) throws -> [UInt8] {
        let renderer = ImageRenderer(content: view.background(Color.white).environment(\.widgetIsReloading, reloading))
        let image = try #require(renderer.cgImage)
        var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &pixels,
            width: image.width,
            height: image.height,
            bitsPerComponent: 8,
            bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return pixels
    }
}
