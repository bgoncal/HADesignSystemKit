#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// An editor's fields in a ``HAFormPage``, with what such a page has besides fields: a note, rows that
/// lead somewhere or switch something, a grouped list and the button that deletes.
struct FormPageSample: View {
    let style: HAComponentStyle
    /// Whether the fields are on a page of their own making, on the ground such a page has.
    var isLaidOutByHand = false

    /// How tall the page is drawn, which scrolls and has no height of its own.
    private var height: CGFloat { style.isPlatform ? 760 : 700 }

    var body: some View {
        if isLaidOutByHand {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HAInput(label: "Name", text: .constant("Kitchen"), isRequired: true)
                HASwitchField(label: "Visible", isOn: .constant(true))
                HADateInput(value: .constant(nil), label: "Since")
            }
            .padding(DesignSystem.Spaces.two)
            .haFormGround()
            .haComponentStyle(style)
        } else {
            page
        }
    }

    private var page: some View {
        HAFormPage {
            HAFormNote("Areas are how you find your devices.")
            HAInput(label: "Name", text: .constant("Kitchen"), isRequired: true)
            HASelect(
                label: "Floor",
                options: [.init(id: "ground", title: "Ground floor"), .init(id: "first", title: "First floor")],
                selection: .constant("ground")
            )
            HAListItemSwitch(
                headline: "Visible",
                supportingText: "Hidden areas are left out of dashboards.",
                isOn: .constant(true)
            )
            HAListItemNavigation(headline: "Voice assistants", supportingText: "Configure aliases") {}
            HAGroupedList(header: "Devices") {
                HAListItemValue(label: "Lights", value: "3")
                HAListItemButton(headline: "Open the area", icon: .sofaIcon) {}
            }
            Section {
                HAFormButton("Delete", role: .destructive) {}
            }
        }
        .haComponentStyle(style)
        .frame(height: height)
    }
}

#Preview {
    FormPageSample(style: .platform)
}
#endif
