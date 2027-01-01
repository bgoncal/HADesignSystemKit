#if !os(watchOS)
import SwiftUI

/// A rounded tile with a round notch cut out of it, for a badge to stand apart from it on any ground.
struct HAOutcomeTileShape: Shape {
    let cornerRadius: CGFloat
    /// The square around the notch, in the tile's own coordinates.
    let notch: CGRect

    func path(in rect: CGRect) -> Path {
        let tile = Path(roundedRect: rect, cornerRadius: cornerRadius, style: .continuous).cgPath
        let hole = Path(ellipseIn: notch.offsetBy(dx: rect.minX, dy: rect.minY)).cgPath
        return Path(tile.subtracting(hole))
    }
}

#Preview {
    HAOutcomeTileShape(cornerRadius: 24, notch: CGRect(x: 71, y: 71, width: 38, height: 38))
        .frame(width: 96, height: 96)
}
#endif
