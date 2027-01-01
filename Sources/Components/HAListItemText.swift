#if !os(watchOS)
import SwiftUI

/// What a row of a list says: a headline and, under it, an optional supporting line. The middle
/// column of the frontend's `ha-row-item`.
///
/// Inside a `Form` of the system's look (``HAComponentStyle/platformRow``) it is in the sizes of the
/// system's rows, and a headline takes the lines it needs.
public struct HAListItemText: View {
    @Environment(\.haComponentStyle) private var style
    private let headline: String
    private let supportingText: String?
    private let wrapsSupportingText: Bool

    /// - Parameter wrapsSupportingText: Lets the supporting line run to as many lines as it
    ///   needs, where the frontend sets `wrap-supporting-text`.
    public init(headline: String, supportingText: String? = nil, wrapsSupportingText: Bool = false) {
        self.headline = headline
        self.supportingText = supportingText
        self.wrapsSupportingText = wrapsSupportingText
    }

    public var body: some View {
        if style == .platformRow {
            VStack(alignment: .leading, spacing: 2) {
                Text(headline)
                    .font(.body)
                    .foregroundStyle(.primary)
                if let supportingText, !supportingText.isEmpty {
                    Text(supportingText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        } else {
            frontendText
        }
    }

    private var frontendText: some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(headline)
                .haFont(.system(size: 14))
                .haTextStyle(.primary)
                .lineLimit(1)
            if let supportingText, !supportingText.isEmpty {
                Text(supportingText)
                    // `--ha-font-size-s`.
                    .haFont(.system(size: 12))
                    .haSecondaryText()
                    .lineLimit(wrapsSupportingText ? nil : 1)
                    .fixedSize(horizontal: false, vertical: wrapsSupportingText)
            }
        }
        .multilineTextAlignment(.leading)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
        HAListItemText(headline: "Voice assistants", supportingText: "Configure aliases and expose settings")
        HAListItemText(headline: "Enabled")
    }
    .padding()
}
#endif
