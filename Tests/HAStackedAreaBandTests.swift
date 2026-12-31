@testable import HADesignSystemKit
import SwiftUI
import Testing

struct HAStackedAreaBandTests {
    private let noon = Date(timeIntervalSince1970: 1_787_961_600)

    private func series(_ id: String, _ values: [Double]) -> HAStackedAreaSeries {
        HAStackedAreaSeries(id: id, name: id, color: .red, points: values.enumerated().map { index, value in
            .init(date: noon.addingTimeInterval(Double(index) * 3600), value: value)
        })
    }

    @Test func whatIsOverNothingAndWhatIsUnderItArePiledUpApart() {
        let bands = HAStackedAreaBand.bands(of: [
            series("solar", [2, 0]), series("battery", [-1, 1]), series("grid", [-0.5, 3]),
        ])
        #expect(bands.map { $0.map { [$0.low, $0.high] } } == [
            [[0, 2], [0, 0]],
            [[-1, 0], [0, 1]],
            [[-1.5, -1], [1, 4]],
        ])
        #expect(bands[0].map(\.date) == [noon, noon.addingTimeInterval(3600)])
    }

    /// What is given back at noon only is not on top of what is used in the morning.
    @Test func aSeriesUnderNothingStaysThereWhereItIsNothing() {
        let bands = HAStackedAreaBand.bands(of: [series("grid", [2, 0]), series("returned", [0, -1])])
        #expect(bands[1].map { [$0.low, $0.high] } == [[0, 0], [-1, 0]])
    }

    @Test func nothingHasNoBands() {
        #expect(HAStackedAreaBand.bands(of: []).isEmpty)
        #expect(HAStackedAreaBand.bands(of: [series("solar", [])]) == [[]])
    }
}
