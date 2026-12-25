#if !os(watchOS)
import Foundation

/// What an alarm's card asks for before it arms or disarms: the entity's `code_format`.
public enum HAAlarmCodeEntry: String, CaseIterable, Sendable {
    /// Nothing: the alarm has no code, or the server knows it.
    case none
    /// A field for a code of any characters.
    case text
    /// A field and a keypad, for a code of digits.
    case number
}
#endif
