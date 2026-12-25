#if !os(watchOS)
import SwiftUI

/// The keys an alarm's code is typed with: the `#keypad` of the frontend's `hui-alarm-panel-card`.
/// Laid out left to right in every language, as a phone's is.
public struct HAAlarmKeypad: View {
    @Binding private var code: String

    private static let keySize: CGFloat = 56
    private static let digitSize: CGFloat = 24
    private static let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"]]

    public init(code: Binding<String>) {
        _code = code
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            ForEach(Self.rows, id: \.self) { row in
                HStack(spacing: DesignSystem.Spaces.two) {
                    ForEach(row, id: \.self) { digit($0) }
                }
            }
            HStack(spacing: DesignSystem.Spaces.two) {
                // The whole code at once, as in the frontend.
                HAControlButton(
                    icon: .closeIcon,
                    label: HADesignSystemEnvironment.current.strings.clearValue,
                    isDisabled: code.isEmpty,
                    size: Self.keySize,
                    cornerRadius: Self.keySize / 2,
                    iconSize: Self.digitSize,
                    tint: .haErrorColor
                ) {
                    code = ""
                }
                digit("0")
                Color.clear
                    .frame(width: Self.keySize, height: Self.keySize)
            }
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func digit(_ digit: String) -> some View {
        HAControlButton(
            title: digit,
            size: Self.keySize,
            cornerRadius: Self.keySize / 2,
            titleSize: Self.digitSize,
            titlePadding: .zero
        ) {
            code += digit
        }
    }
}

#Preview {
    HAAlarmKeypad(code: .constant("12"))
        .padding()
}

extension HAAlarmKeypad: FrontendComponent {
    public static var frontendComponentName: String { "hui-alarm-panel-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}
#endif
