#if !os(watchOS)
import HAIconicKit
import SwiftUI

/// An alarm panel: its name and the state it is in, what it can be set to, and what its code is
/// typed with. The SwiftUI counterpart of the frontend's `hui-alarm-panel-card`.
public struct HAAlarmPanelCard: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight

    /// The mode that ends every other one, in the colour of something that cannot be taken back.
    public static let disarmId = "disarm"

    private let name: String
    private let state: String
    private let stateColor: Color
    private let icon: MaterialDesignIcons?
    private let modes: [HAControlSelectOption]
    private let codeLabel: String
    private let codeEntry: HAAlarmCodeEntry
    private let pulses: Bool
    @Binding private var code: String
    private let onState: (() -> Void)?
    private let onMode: (HAControlSelectOption) -> Void

    private static let codeFieldWidth: CGFloat = 150

    /// - Parameters:
    ///   - stateColor: What the state's pill is filled with.
    ///   - modes: What it can be set to from here, e.g. Home and Away while it is disarmed. One
    ///     whose id is ``disarmId`` is drawn as the dangerous one.
    ///   - codeEntry: What the alarm wants to be told before it does any of them.
    ///   - pulses: Whether the state's pill pulses: triggered, arming or pending.
    ///   - onState: What tapping the state opens.
    public init(
        name: String,
        state: String,
        stateColor: Color = .haDisabled,
        icon: MaterialDesignIcons? = nil,
        modes: [HAControlSelectOption],
        code: Binding<String> = .constant(""),
        codeEntry: HAAlarmCodeEntry = .none,
        codeLabel: String = "Code",
        pulses: Bool = false,
        onState: (() -> Void)? = nil,
        onMode: @escaping (HAControlSelectOption) -> Void
    ) {
        self.name = name
        self.state = state
        self.stateColor = stateColor
        self.icon = icon
        self.modes = modes
        _code = code
        self.codeEntry = codeEntry
        self.codeLabel = codeLabel
        self.pulses = pulses
        self.onState = onState
        self.onMode = onMode
    }

    public var body: some View {
        HACard {
            VStack(spacing: .zero) {
                header
                // The frontend's `#armActions` wrap, centred: a label is never broken, a button
                // that does not fit goes to the next line.
                FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
                    ForEach(modes) { mode in
                        Button(mode.label) { onMode(mode) }
                            .buttonStyle(.haCompact(
                                mode.id == Self.disarmId ? .danger : .brand,
                                appearance: .quiet,
                                size: .small
                            ))
                            .lineLimit(1)
                            .fixedSize()
                            .disabled(mode.isDisabled)
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.two)
                if codeEntry != .none {
                    HAInput(
                        label: codeLabel,
                        text: $code,
                        type: codeEntry == .number ? .numericPassword : .password,
                        canReveal: false
                    )
                    .frame(maxWidth: Self.codeFieldWidth)
                    .padding(DesignSystem.Spaces.one)
                }
                if codeEntry == .number {
                    HAAlarmKeypad(code: $code)
                }
            }
            .padding(.bottom, DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil, alignment: .top)
        }
        .accessibilityElement(children: .contain)
    }

    private var header: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Text(name)
                .haFont(.cardHeader)
                .haTextColor(.cardHeader)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            HAAlarmStateChip(state: state, icon: icon, color: stateColor, pulses: pulses, onTap: onState)
                .fixedSize()
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.top, DesignSystem.Spaces.oneAndHalf)
        .padding(.bottom, DesignSystem.Spaces.two)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAAlarmPanelCard(
            name: "Alarm",
            state: "Disarmed",
            icon: .shieldOffIcon,
            modes: [.init(id: "home", label: "Arm home"), .init(id: "away", label: "Arm away")],
            onMode: { _ in }
        )
        HAAlarmPanelCard(
            name: "Alarm",
            state: "Armed away",
            stateColor: .haSuccessColor,
            icon: .shieldLockIcon,
            modes: [.init(id: HAAlarmPanelCard.disarmId, label: "Disarm")],
            code: .constant("123"),
            codeEntry: .number,
            onMode: { _ in }
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAAlarmPanelCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-alarm-panel-card" }
    public static var frontendComponentVersion: String { "2026-12-25" }
}

#endif
