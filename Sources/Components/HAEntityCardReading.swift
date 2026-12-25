#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// What ``HAEntityCard`` and ``HASensorCard`` lead with: the name and the icon in one line, and the
/// value large under them. The frontend's sensor card is its entity card with a graph under it.
struct HAEntityCardReading: View {
    let name: String
    let icon: MaterialDesignIcons?
    let color: Color
    let value: String
    let unit: String?

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            HStack(spacing: DesignSystem.Spaces.one) {
                Text(name)
                    .haFont(.callout.weight(.medium))
                    .haSecondaryText()
                    .lineLimit(1)
                Spacer(minLength: .zero)
                if let icon {
                    HAStateGlyph(icon: icon, size: 24, color: color)
                }
            }
            .frame(minHeight: 40)
            // The unit rides small against the value's baseline.
            HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.half) {
                Text(value)
                    .haFont(.title)
                if let unit {
                    Text(unit)
                        .haFont(.callout)
                        .haSecondaryText()
                }
            }
            .lineLimit(1)
            // The frontend pulls the value up by 4 under its 40pt line.
            .padding(.top, -DesignSystem.Spaces.half)
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, DesignSystem.Spaces.one)
        .padding(.bottom, DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HAEntityCardReading(name: "Living room", icon: .thermometerIcon, color: .haPrimary, value: "21.5", unit: "°C")
}
#endif
