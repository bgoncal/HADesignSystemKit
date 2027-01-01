#if os(macOS)
import SwiftUI

// The screens are written once for iOS and macOS. SwiftUI marks its navigation bar, keyboard and
// full-screen presentation API unavailable on macOS rather than ignoring it, which would otherwise put
// an `#if` around a modifier on nearly every screen. The declarations below take their place on macOS:
// each one either maps to what the Mac offers instead or does nothing where the concept has no Mac
// equivalent. The compiler prefers them because the SwiftUI originals are unavailable here.

// MARK: - Navigation bar

public extension View {
    func navigationBarTitleDisplayMode(_: NavigationBarTitleDisplayMode) -> some View {
        self
    }

    func navigationBarHidden(_: Bool) -> some View {
        self
    }

    func statusBarHidden(_: Bool = true) -> some View {
        self
    }
}

public extension NavigationViewStyle where Self == DefaultNavigationViewStyle {
    /// Only a name: the default style, which lays a `NavigationView` out in columns. A screen that must stack
    /// uses `NavigationStack` instead.
    static var stack: DefaultNavigationViewStyle { .automatic }
}

/// A Mac sheet draws no buttons in its top corners: `.navigation` and `.primaryAction` are left out of it
/// without a word. These are drawn in both a window's toolbar and the bar at the foot of a sheet.
public extension ToolbarItemPlacement {
    static var topBarLeading: ToolbarItemPlacement { .cancellationAction }
    static var topBarTrailing: ToolbarItemPlacement { .automatic }
    static var navigationBarLeading: ToolbarItemPlacement { .cancellationAction }
    static var navigationBarTrailing: ToolbarItemPlacement { .automatic }
    static var bottomBar: ToolbarItemPlacement { .automatic }
}
}

// MARK: - Presentation

public extension View {
    /// A Mac app presents in a sheet attached to its window; there is no full-screen cover.
    func fullScreenCover(
        isPresented: Binding<Bool>,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        sheet(isPresented: isPresented, onDismiss: onDismiss) {
            content()
                .environment(\.isPresentedInMacSheet, true)
        }
    }

    /// A Mac app presents in a sheet attached to its window; there is no full-screen cover.
    func fullScreenCover<Item: Identifiable>(
        item: Binding<Item?>,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Item) -> some View
    ) -> some View {
        sheet(item: item, onDismiss: onDismiss) { item in
            content(item)
                .environment(\.isPresentedInMacSheet, true)
        }
    }
}

// MARK: - Lists

public extension ListStyle where Self == InsetListStyle {
    static var insetGrouped: InsetListStyle { .inset }
    static var grouped: InsetListStyle { .inset }
}

public extension View {
    func listSectionSpacing(_: ListSectionSpacing) -> some View {
        self
    }

    func listSectionSpacing(_: CGFloat) -> some View {
        self
    }

    func listRowSpacing(_: CGFloat?) -> some View {
        self
    }
}

// MARK: - Text input

public extension View {
    func keyboardType(_: KeyboardType) -> some View {
        self
    }

    func autocapitalization(_: TextAutocapitalizationType) -> some View {
        self
    }

    func textInputAutocapitalization(_: TextInputAutocapitalization?) -> some View {
        self
    }
}
#endif
