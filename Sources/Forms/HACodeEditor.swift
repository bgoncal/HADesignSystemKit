#if !os(watchOS) && !os(tvOS)
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Text of a file being written: YAML or a template. In one width of letter, filling the place it is
/// given and scrolling in it, so that a long one stays quick to type in. The SwiftUI counterpart of
/// `ha-code-editor`.
///
/// It leaves what is typed alone: no curly quotes, no long dashes and no corrections, each of which
/// would make another file of it.
public struct HACodeEditor {
    @Environment(\.isEnabled) private var isEnabled
    @Binding private var text: String
    private let label: String

    /// - Parameter label: what it is called, for whoever cannot see it.
    public init(label: String, text: Binding<String>) {
        self.label = label
        _text = text
    }

    public func makeCoordinator() -> HACodeEditorCoordinator {
        HACodeEditorCoordinator(text: $text)
    }
}

#if os(macOS)
extension HACodeEditor: NSViewRepresentable {
    public func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        scrollView.drawsBackground = false
        guard let view = scrollView.documentView as? NSTextView else {
            return scrollView
        }
        view.delegate = context.coordinator
        view.drawsBackground = false
        view.isRichText = false
        view.allowsUndo = true
        view.textColor = .label
        view.font = .monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        view.isAutomaticSpellingCorrectionEnabled = false
        view.isAutomaticTextReplacementEnabled = false
        view.isContinuousSpellCheckingEnabled = false
        view.isAutomaticQuoteSubstitutionEnabled = false
        view.isAutomaticDashSubstitutionEnabled = false
        view.smartInsertDeleteEnabled = false
        view.usesFindBar = true
        view.textContainerInset = NSSize(width: DesignSystem.Spaces.one, height: DesignSystem.Spaces.two)
        return scrollView
    }

    public func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let view = scrollView.documentView as? NSTextView else {
            return
        }
        context.coordinator.text = $text
        view.setAccessibilityLabel(label)
        view.isEditable = isEnabled
        // What is being typed is there already; setting it again would move the cursor.
        if view.string != text {
            view.string = text
        }
    }
}
#else
extension HACodeEditor: UIViewRepresentable {
    public func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.delegate = context.coordinator
        view.backgroundColor = .clear
        view.textColor = .haThemed("primary-text-color", fallback: .label)
        view.font = UIFontMetrics(forTextStyle: .body)
            .scaledFont(for: .monospacedSystemFont(ofSize: 13, weight: .regular))
        view.adjustsFontForContentSizeCategory = true
        view.autocorrectionType = .no
        view.autocapitalizationType = .none
        view.spellCheckingType = .no
        view.smartQuotesType = .no
        view.smartDashesType = .no
        view.smartInsertDeleteType = .no
        view.alwaysBounceVertical = true
        view.keyboardDismissMode = .interactive
        view.isFindInteractionEnabled = true
        view.textContainerInset = UIEdgeInsets(
            top: DesignSystem.Spaces.two,
            left: DesignSystem.Spaces.oneAndHalf,
            bottom: DesignSystem.Spaces.two,
            right: DesignSystem.Spaces.oneAndHalf
        )
        return view
    }

    public func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.text = $text
        view.accessibilityLabel = label
        view.isEditable = isEnabled
        // What is being typed is there already; setting it again would move the cursor.
        if view.text != text {
            view.text = text
        }
    }
}
#endif

#Preview {
    HACodeEditor(label: "Configuration", text: .constant("title: Home\nviews:\n  - title: \"Living room\""))
}

extension HACodeEditor: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-code-editor"
    }

    public static var frontendComponentVersion: String {
        "2026-12-03"
    }
}
#endif
