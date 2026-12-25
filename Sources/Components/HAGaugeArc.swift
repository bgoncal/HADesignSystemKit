#if !os(watchOS)
import SwiftUI

/// A stretch of the half circle of an ``HAGauge``, in the dial's own 100 by 55 units with the
/// centre at (50, 50) and a radius of 40.
struct HAGaugeArc: Shape {
    /// Where it starts and ends along the half circle, from 0 to 1.
    let start: Double
    var end: Double

    var animatableData: Double {
        get { end }
        set { end = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 100
        var path = Path()
        guard end > start else { return path }
        path.addArc(
            center: CGPoint(x: rect.minX + 50 * scale, y: rect.minY + 50 * scale),
            radius: 40 * scale,
            startAngle: .degrees(180 + 180 * start),
            endAngle: .degrees(180 + 180 * end),
            clockwise: false
        )
        return path
    }
}

#Preview {
    HAGaugeArc(start: 0.1, end: 0.7)
        .stroke(Color.haPrimary, lineWidth: 24)
        .aspectRatio(100 / 55, contentMode: .fit)
        .padding()
}
#endif
