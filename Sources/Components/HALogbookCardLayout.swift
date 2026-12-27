#if !os(watchOS)
/// How a ``HALogbookCard`` writes its entries: the layouts of the frontend's `ha-logbook-entry` a
/// card uses.
public enum HALogbookCardLayout: String, CaseIterable, Sendable {
    /// What changed over where and when, for a card of several entities.
    case list
    /// Only what the entity became, on one line, for a card of one.
    case inline
}
#endif
