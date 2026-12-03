import Foundation

/// Where a live channel's tracklist crosses from one programme into another,
/// with no schedule, listener or view, so the rule is tested on plain dates.
public enum ShowBreaks {
    public struct Break: Equatable {
        /// The row the divider sits above.
        public let row: Int
        /// The programme that row started in, as an index into `shows`; nil
        /// when the schedule has no programme at that time.
        public let show: Int?

        public init(row: Int, show: Int?) {
            self.row = row
            self.show = show
        }
    }

    /// - Parameters:
    ///   - starts: each row's start time, newest first; a row without one stays
    ///     in the run above it.
    ///   - shows: the published programmes; a row at a programme's start belongs
    ///     to it, a row at its end does not.
    ///   - header: the programme the list's heading already names, which gets
    ///     no divider at the top. Nil (no schedule yet) means no dividers.
    public static func find(starts: [Date?], shows: [DateInterval], header: Int?) -> [Break] {
        guard let header, shows.indices.contains(header) else { return [] }
        var run: Int? = header
        var breaks: [Break] = []
        for (row, start) in starts.enumerated() {
            guard let start else { continue }
            let show = shows.firstIndex { $0.start <= start && start < $0.end }
            guard show != run else { continue }
            breaks.append(Break(row: row, show: show))
            run = show
        }
        return breaks
    }

    /// The finished programmes worth keeping, newest first: one per start time
    /// (the later entry wins, so a refetched slot replaces the held one), none
    /// that ended `maxAge` or longer ago.
    public static func history<Slot>(_ slots: [Slot], now: Date, maxAge: TimeInterval,
                                     times: (Slot) -> (start: Date, end: Date)?) -> [Slot] {
        var byStart: [Date: Slot] = [:]
        for slot in slots {
            guard let t = times(slot), now.timeIntervalSince(t.end) < maxAge else { continue }
            byStart[t.start] = slot
        }
        return byStart.sorted { $0.key > $1.key }.map(\.value)
    }
}
