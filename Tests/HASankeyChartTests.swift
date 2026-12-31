@testable import HADesignSystemKit
import SwiftUI
import Testing

/// Which node a tap on a flow diagram is for. A box is thinner than a finger.
@MainActor
struct HASankeyChartTests {
    private let nodes = [
        HASankeyNode(id: "solar", value: 1, column: 0, isTappable: true),
        HASankeyNode(id: "grid", value: 1, column: 0),
        HASankeyNode(id: "home", value: 2, column: 1, isTappable: true),
    ]

    private func tapped(_ x: CGFloat, _ y: CGFloat) -> String? {
        let links = [HASankeyLink(source: "solar", target: "home"), HASankeyLink(source: "grid", target: "home")]
        let layout = HASankeyLayout(nodes: nodes, links: links, size: CGSize(width: 300, height: 206))
        return HASankeyChart(nodes: nodes, links: links).node(at: CGPoint(x: x, y: y), in: layout)?.id
    }

    @Test func aTapOnABoxOrBesideItIsForItsNode() {
        #expect(tapped(6, 50) == "solar")
        #expect(tapped(25, 50) == "solar")
        #expect(tapped(280, 150) == "home")
    }

    @Test func aTapBetweenThemOrOnOneThatDoesNothingIsForNone() {
        #expect(tapped(150, 50) == nil)
        #expect(tapped(6, 160) == nil)
    }
}
