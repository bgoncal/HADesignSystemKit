/// What an ``HATodoListAction`` asks before it runs, in a dialog that points at the menu it was picked
/// from.
///
/// Frontend counterpart: the options of `showConfirmationDialog`.
public struct HATodoListConfirmation {
    public let title: String
    public let message: String?
    public let confirmTitle: String
    public let cancelTitle: String

    public init(title: String, message: String? = nil, confirmTitle: String, cancelTitle: String) {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.cancelTitle = cancelTitle
    }
}
