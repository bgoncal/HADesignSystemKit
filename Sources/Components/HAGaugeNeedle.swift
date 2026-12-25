#if !os(watchOS)
import SwiftUI

/// The teardrop that rides the arc of an ``HAGauge`` and marks its value: the `needle` path of the
/// frontend's `ha-gauge`, in the dial's own 100 by 55 units with the centre at (50, 50).
struct HAGaugeNeedle: Shape {
    /// How far along the half circle it points, from 0 to 1.
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        // Pointing left, as at the lowest value.
        var path = Path()
        path.move(to: CGPoint(x: -34, y: -3))
        path.addLine(to: CGPoint(x: -40, y: -1))
        path.addArc(
            center: CGPoint(x: -40, y: 0),
            radius: 1,
            startAngle: .degrees(270),
            endAngle: .degrees(90),
            clockwise: true
        )
        path.addLine(to: CGPoint(x: -34, y: 3))
        path.addArc(
            center: CGPoint(x: -34, y: 0),
            radius: 3,
            startAngle: .degrees(90),
            endAngle: .degrees(270),
            clockwise: true
        )
        path.closeSubpath()

        let scale = rect.width / 100
        return path.applying(
            CGAffineTransform(translationX: rect.minX + 50 * scale, y: rect.minY + 50 * scale)
                .scaledBy(x: scale, y: scale)
                .rotated(by: .pi * fraction)
        )
    }
}

#Preview {
    HAGaugeNeedle(fraction: 0.3)
        .aspectRatio(100 / 55, contentMode: .fit)
        .padding()
}
#endif
