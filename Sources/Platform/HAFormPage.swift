#if !os(watchOS)
import SwiftUI

/// What a page or a sheet made of fields is laid out in.
///
/// In the frontend's look it is a column that scrolls, with the frontend's gutters. In the system's
/// (``HAComponentStyle``) it is the system's inset grouped list, an ``HAInsetList``: the page behind is
/// the gray one, and the fields are the rows of its white sections. What is put in a `Section` gets a
/// section of its own there, and changes nothing in the frontend's look.
public struct HAFormPage<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    private let spacing: CGFloat
    private let content: Content

    /// - Parameter spacing: what is between two fields in the frontend's look.
    public init(spacing: CGFloat = DesignSystem.Spaces.three, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        Group {
            if style.isPlatform {
                HAInsetList { content }
                    .haComponentStyle(.platformRow)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: spacing) { content }
                        .padding(DesignSystem.Spaces.two)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

#Preview("Platform") {
    HAFormPage {
        HAInput(label: "Name", text: .constant("Kitchen"))
        HASwitchField(label: "Use SSL", isOn: .constant(true))
        Section {
            HAFormButton("Delete", role: .destructive) {}
        }
    }
    .haComponentStyle(.platform)
}

#Preview {
    HAFormPage {
        HAInput(label: "Name", text: .constant("Kitchen"))
        HASwitchField(label: "Use SSL", isOn: .constant(true))
        HAFormButton("Delete", role: .destructive) {}
    }
}
#endif
