#if !os(watchOS) && !os(tvOS)
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Tells ``HACodeEditor`` what was typed, and keeps the indentation of a line on the next one.
public final class HACodeEditorCoordinator: NSObject {
    var text: Binding<String>

    init(text: Binding<String>) {
        self.text = text
    }

    /// The blanks a line begins with, as far as the cursor.
    static func indentation(ofLineAt location: Int, in text: String) -> String? {
        let text = text as NSString
        guard location <= text.length else {
            return nil
        }
        let line = text.lineRange(for: NSRange(location: location, length: 0))
        let before = text.substring(with: NSRange(location: line.location, length: location - line.location))
        return String(before.prefix { $0 == " " })
    }
}

#if os(macOS)
extension HACodeEditorCoordinator: NSTextViewDelegate {
    public func textDidChange(_ notification: Notification) {
        guard let view = notification.object as? NSTextView else {
            return
        }
        text.wrappedValue = view.string
    }

    public func textView(
        _ textView: NSTextView,
        shouldChangeTextIn range: NSRange,
        replacementString replacement: String?
    ) -> Bool {
        guard replacement == "\n",
              let indentation = Self.indentation(ofLineAt: range.location, in: textView.string),
              !indentation.isEmpty else {
            return true
        }
        textView.insertText("\n" + indentation, replacementRange: range)
        return false
    }
}
#else
extension HACodeEditorCoordinator: UITextViewDelegate {
    public func textViewDidChange(_ textView: UITextView) {
        text.wrappedValue = textView.text
    }

    public func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText replacement: String
    ) -> Bool {
        guard replacement == "\n",
              let indentation = Self.indentation(ofLineAt: range.location, in: textView.text),
              !indentation.isEmpty,
              let start = textView.position(from: textView.beginningOfDocument, offset: range.location),
              let end = textView.position(from: start, offset: range.length),
              let replaced = textView.textRange(from: start, to: end) else {
            return true
        }
        textView.replace(replaced, withText: "\n" + indentation)
        return false
    }
}
#endif
#endif
