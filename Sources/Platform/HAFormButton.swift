#if !os(watchOS)
import SwiftUI

/// A button among the fields of a form, or the one at its end that deletes what the form is about: the
/// frontend's wide one, or in the system's look words on a row, red for what destroys. Give the one that
/// deletes a `Section` of its own in an ``HAFormPage``, and put the dialog that asks first on it.
public struct HAFormButton: View {
    @Environment(\.haComponentStyle) private var style
    private let title: String
    private let role: ButtonRole?
    private let action: () -> Void

    public init(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.action = action
    }

    public var body: some View {
        if style.isPlatform {
            Button(role: role, action: action) {
                Text(title)
                    .frame(maxWidth: .infinity, alignment: role == .destructive ? .center : .leading)
                    .contentShape(Rectangle())
            }
            // A row with more than one button would press them all otherwise.
            .buttonStyle(.borderless)
            .tint(role == .destructive ? .red : .haPrimary)
        } else if role == .destructive {
            Button(title, role: role, action: action)
                .buttonStyle(.secondaryNegativeButton)
        } else {
            Button(title, action: action)
                .buttonStyle(.secondaryButton)
        }
    }
}

#Preview("Platform") {
    HAFormPage {
        HAFormButton("Try voice") {}
        Section {
            HAFormButton("Delete", role: .destructive) {}
        }
    }
    .haComponentStyle(.platform)
}

#Preview {
    VStack {
        HAFormButton("Try voice") {}
        HAFormButton("Delete", role: .destructive) {}
    }
    .padding()
}
#endif
