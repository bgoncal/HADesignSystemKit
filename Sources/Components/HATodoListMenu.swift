#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// The menu at the end of an ``HATodoListSection``'s heading. An action that asks first does so in a
/// dialog on the menu, so that it points at what was tapped.
struct HATodoListMenu: View {
    let actions: [HATodoListAction]

    /// Kept once answered, so that the dialog keeps its words while it leaves.
    @State private var asked: HATodoListAction?
    @State private var isAsking = false

    var body: some View {
        Menu {
            ForEach(actions) { action in
                Button(role: action.isDestructive ? .destructive : nil) {
                    if action.confirmation == nil {
                        action.action()
                    } else {
                        asked = action
                        isAsking = true
                    }
                } label: {
                    Label {
                        Text(action.title)
                    } icon: {
                        MaterialDesignIconsImage(icon: action.icon, size: 24)
                    }
                }
            }
        } label: {
            MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                .foregroundStyle(Color.haOnNeutralQuiet)
                .frame(width: 48, height: 48)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.moreInformation))
        .confirmationDialog(
            asked?.confirmation?.title ?? "",
            isPresented: $isAsking,
            titleVisibility: .visible,
            presenting: asked
        ) { action in
            if let confirmation = action.confirmation {
                Button(
                    confirmation.confirmTitle,
                    role: action.isDestructive ? .destructive : nil,
                    action: action.action
                )
                Button(confirmation.cancelTitle, role: .cancel) {}
            }
        } message: { action in
            if let message = action.confirmation?.message {
                Text(message)
            }
        }
    }
}

#Preview {
    HATodoListMenu(actions: [HATodoListAction(
        id: "clear",
        title: "Clear items",
        icon: .deleteSweepIcon,
        isDestructive: true,
        confirmation: HATodoListConfirmation(
            title: "Delete items?",
            message: "Do you want to permanently delete 2 items?",
            confirmTitle: "Delete",
            cancelTitle: "Cancel"
        )
    ) {}])
}

#endif
