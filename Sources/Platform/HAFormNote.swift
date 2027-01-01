#if !os(watchOS)
import SwiftUI

/// What a form says or shows for itself between its fields: what it is for, what happens once it is
/// sent, a code to scan. In the system's look, in an ``HAFormPage``, it stands on the page and not on a
/// white row, as the text around the sections of the system's forms does.
public struct HAFormNote<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        if style == .platformRow {
            Section {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    content
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(
                    top: .zero,
                    leading: DesignSystem.Spaces.two,
                    bottom: .zero,
                    trailing: DesignSystem.Spaces.two
                ))
            }
        } else {
            content
        }
    }
}

public extension HAFormNote where Content == Text {
    init(_ text: String) {
        self.init { Text(text) }
    }
}

#Preview {
    HAFormPage {
        HAFormNote("Enter the address of the blueprint you want to import.")
        HAInput(label: "Address", text: .constant(""), type: .url)
    }
    .haComponentStyle(.platform)
}
#endif
