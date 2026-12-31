#if os(iOS)
@testable import HADesignSystemKit
import SwiftUI
import Testing
import UIKit

/// A picture in Markdown: as large as it is and no wider than the text, fetched by what the
/// environment names, and its alternative text while there is nothing to show.
@MainActor
struct HAMarkdownImageViewTests {
    private static let markdown = "![The pairing code](/api/pairing.svg)"
    private static let picture = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 60)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 100, height: 60))
    }

    /// Counts what was asked of a loader.
    private final class Requests: @unchecked Sendable {
        private let lock = NSLock()
        private var sources: [String] = []

        func add(_ source: String) {
            lock.withLock { sources.append(source) }
        }

        var all: [String] {
            lock.withLock { sources }
        }
    }

    @Test func aPictureAtHandIsShownAtOnceAtItsOwnSize() async {
        let requests = Requests()
        let host = Host(Self.markdown, loader: HAMarkdownImageLoader(cached: { _ in Self.picture }, load: {
            requests.add($0)
            return nil
        }))
        defer { host.close() }

        #expect(host.height(width: 300) == 60)
        await host.wait(0.2)
        #expect(requests.all.isEmpty)
    }

    @Test func aPictureIsNoWiderThanTheText() {
        let host = Host(Self.markdown, loader: HAMarkdownImageLoader(cached: { _ in Self.picture }, load: { _ in nil }))
        defer { host.close() }

        #expect(host.height(width: 50) == 30)
    }

    /// Its height follows from its width, however little room it is offered.
    @Test func aPictureIsNotSqueezedWhereThereIsLittleRoom() {
        let host = Host(Self.markdown, loader: HAMarkdownImageLoader(cached: { _ in Self.picture }, load: { _ in nil }))
        defer { host.close() }

        #expect(host.height(width: 300, within: 0) == 60)
    }

    @Test func aPictureIsFetchedByItsAddressAndShownOnceItIsThere() async {
        let requests = Requests()
        let host = Host(Self.markdown, loader: HAMarkdownImageLoader { source in
            requests.add(source)
            return Self.picture
        })
        defer { host.close() }

        await #expect(host.waitUntil { host.height(width: 300) == 60 })
        #expect(requests.all == ["/api/pairing.svg"])
    }

    @Test func aPictureThatCannotBeHadIsItsAlternativeText() async {
        let requests = Requests()
        let text = Host("The pairing code", loader: nil)
        defer { text.close() }
        let host = Host(Self.markdown, loader: HAMarkdownImageLoader { source in
            requests.add(source)
            return nil
        })
        defer { host.close() }

        await #expect(host.waitUntil { !requests.all.isEmpty && host.height(width: 300) == text.height(width: 300) })
    }

    @Test func withNothingToFetchItAPictureIsItsAlternativeText() {
        let text = Host("The pairing code", loader: nil)
        defer { text.close() }
        let host = Host(Self.markdown, loader: nil)
        defer { host.close() }

        #expect(host.height(width: 300) == text.height(width: 300))
        #expect(host.height(width: 300) > 0)
    }

    @Test func aPictureWithNoAlternativeTextAndNothingToShowTakesNoRoom() {
        let host = Host("![](/api/pairing.svg)", loader: nil)
        defer { host.close() }

        #expect(host.height(width: 300) == 0)
    }

    /// Markdown on screen, measured from outside.
    @MainActor
    private final class Host {
        private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        private let controller: UIHostingController<AnyView>

        init(_ markdown: String, loader: HAMarkdownImageLoader?) {
            self.controller = UIHostingController(rootView: AnyView(
                HAMarkdownText(markdown).environment(\.haMarkdownImageLoader, loader)
            ))
            // Measured without the room the window keeps clear at its edges.
            if #available(iOS 16.4, *) {
                controller.safeAreaRegions = []
            }
            window.rootViewController = controller
            window.isHidden = false
            controller.view.layoutIfNeeded()
        }

        func height(width: CGFloat, within height: CGFloat = 10000) -> CGFloat {
            controller.sizeThatFits(in: CGSize(width: width, height: height)).height
        }

        /// Lets the main actor's other work run: a fetch ends on it.
        func wait(_ seconds: TimeInterval) async {
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
        }

        func waitUntil(_ condition: () -> Bool) async -> Bool {
            let deadline = Date().addingTimeInterval(30)
            while !condition(), Date() < deadline {
                await wait(0.01)
            }
            return condition()
        }

        func close() {
            window.isHidden = true
        }
    }
}
#endif
