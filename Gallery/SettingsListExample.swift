#if !os(watchOS)
import HADesignSystemKit
import SwiftUI

/// A screen of settings with each kind of row it is made of. Gallery scaffolding, not a component.
struct SettingsListExample: View {
    let hasEditableRows: Bool

    var body: some View {
        SettingsList(hasEditableRows: hasEditableRows) {
            Section {
                Toggle("A switch", isOn: .constant(true))
                Label("With an icon", systemImage: "antenna.radiowaves.left.and.right")
                Label("Titles line up", systemImage: "iphone")
                HStack {
                    Text("With a menu")
                    Spacer()
                    Menu("Default") {
                        Button("Choice") {}
                    }
                }
                Button("An action") {}
                Button("Destructive", role: .destructive) {}
                Button("A whole row") {}
                    .listRowButton()
            } header: {
                Text("Header")
            } footer: {
                Text("A footer that explains, at some length, what turning the switch on will do.")
                    .settingsListFooter()
            }
        }
        .scrollDisabled(true)
        .frame(height: 480)
    }
}

#Preview {
    SettingsListExample(hasEditableRows: false)
}
#endif
