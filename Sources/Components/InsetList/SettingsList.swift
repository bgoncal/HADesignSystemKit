#if !os(watchOS)
import SwiftUI

/// A screen of settings: sections of rows, each with an optional header and an explanatory footer.
///
/// On iOS this is a `List`, which draws such a screen as inset grouped cards. A `List` on a Mac is a
/// table: its sections run together, and a footer is cut off at one line however long its text is. There
/// the screen is a grouped `Form` instead, which is how System Settings draws the same thing.
///
/// Use it for screens made of a known handful of rows. A list of data stays a `List`: a form builds every
/// row up front.
public struct SettingsList<Content: View>: View {
    private let hasEditableRows: Bool
    private let content: Content

    /// - Parameter hasEditableRows: Whether some rows are moved with `onMove` or deleted with `onDelete`. A
    ///   form on a Mac ignores both, so the screen stays a list there.
    public init(hasEditableRows: Bool = false, @ViewBuilder content: () -> Content) {
        self.hasEditableRows = hasEditableRows
        self.content = content()
    }

    public var body: some View {
        #if os(macOS)
        container
            // A button in a row is the row's action, drawn as text the way a list draws it on iOS, rather
            // than a push button with a bezel of its own sitting inside the row.
            .buttonStyle(SettingsListButtonStyle())
            .menuStyle(SettingsListMenuStyle())
            .labelStyle(SettingsListLabelStyle())
        #else
        List {
            content
        }
        #endif
    }

    #if os(macOS)
    @ViewBuilder
    private var container: some View {
        if hasEditableRows {
            List {
                content
            }
        } else {
            Form {
                content
            }
            .formStyle(.grouped)
        }
    }
    #endif
}

#Preview {
    SettingsList {
        Section {
            Toggle(isOn: .constant(true)) {
                Text(verbatim: "Setting")
            }
        } header: {
            Text(verbatim: "Header")
        } footer: {
            Text(verbatim: "A footer that explains, at some length, what turning the setting on will do.")
        }
    }
}
#endif
