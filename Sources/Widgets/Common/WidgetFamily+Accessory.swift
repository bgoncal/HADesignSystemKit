#if !os(watchOS)
import WidgetKit

// A Mac has no Lock Screen families to compare with, only to match in a `switch`.
extension WidgetFamily {
    var isCircularAccessory: Bool {
        switch self {
        case .accessoryCircular: true
        default: false
        }
    }

    var isRectangularAccessory: Bool {
        switch self {
        case .accessoryRectangular: true
        default: false
        }
    }
}
#endif
