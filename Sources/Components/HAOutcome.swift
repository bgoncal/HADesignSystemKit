#if !os(watchOS)
import SFSafeSymbols
import SwiftUI

/// How something the user went through ended, as an ``HAOutcomeHeader`` marks it.
public enum HAOutcome: CaseIterable, Sendable {
    case success
    /// It stopped before it was done.
    case stopped

    var symbol: SFSymbol {
        switch self {
        case .success: .checkmarkCircleFill
        case .stopped: .exclamationmarkCircleFill
        }
    }

    var color: Color {
        switch self {
        case .success: .haSuccessColor
        case .stopped: .haWarningColor
        }
    }
}
#endif
