#if os(macOS)
import SwiftUI

/// The label of a row in a `SettingsList`, drawn the way a list does on iOS: the icon in the tint colour, and
/// in a column of its own so that the titles line up whatever the size of their icons.
struct SettingsListLabelStyle: LabelStyle {
    private static let iconWidth: CGFloat = 24

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon
                .foregroundStyle(.tint)
                .frame(width: Self.iconWidth)
            configuration.title
        }
    }
}

#Preview {
    Form {
        Label {
            Text(verbatim: "Wide icon")
        } icon: {
            Image(systemName: "antenna.radiowaves.left.and.right")
        }
        Label {
            Text(verbatim: "Narrow icon")
        } icon: {
            Image(systemName: "iphone")
        }
    }
    .formStyle(.grouped)
    .labelStyle(SettingsListLabelStyle())
}
#endif
