import XCTest
import ShowBreaks

final class ShowBreaksTests: XCTestCase {
    private func at(_ t: TimeInterval) -> Date { Date(timeIntervalSince1970: t) }
    /// Newest first: 200–300 on air, then 100–200, a gap, and 0–50.
    private var shows: [DateInterval] {
        [(200, 300), (100, 200), (0, 50)].map { DateInterval(start: at($0.0), end: at($0.1)) }
    }
    private func find(_ starts: [TimeInterval?], header: Int? = 0) -> [ShowBreaks.Break] {
        ShowBreaks.find(starts: starts.map { $0.map(at) }, shows: shows, header: header)
    }

    func testHistoryKeepsOnePerStartNewestFirstAndDropsOldOnes() {
        let kept = ShowBreaks.history([("held", 100.0, 200.0), ("old", 0, 50), ("later", 200, 300), ("refetched", 100, 200)],
                                      now: at(300), maxAge: 250) { (self.at($0.1), self.at($0.2)) }
        XCTAssertEqual(kept.map(\.0), ["later", "refetched"])
    }
    func testRowsFromTheHeaderShowHaveNoDivider() {
        XCTAssertEqual(find([250, 200]), [])
    }
    func testEachEarlierShowOpensWithOneDivider() {
        XCTAssertEqual(find([250, 199, 100, 40]), [.init(row: 1, show: 1), .init(row: 3, show: 2)])
    }
    func testEveryRowOlderPutsADividerOnTop() {
        XCTAssertEqual(find([150, 120]), [.init(row: 0, show: 1)])
    }
    func testAStartInAGapHasNoShow() {
        XCTAssertEqual(find([250, 70, 60, 40]), [.init(row: 1, show: nil), .init(row: 3, show: 2)])
    }
    func testARowWithoutAStartStaysInItsRun() {
        XCTAssertEqual(find([250, nil, 150]), [.init(row: 2, show: 1)])
    }
    func testNoScheduleOrNoRowsMeansNoDividers() {
        XCTAssertEqual(ShowBreaks.find(starts: [at(1)], shows: [], header: nil), [])
        XCTAssertEqual(find([150], header: nil), [])
        XCTAssertEqual(find([]), [])
    }
}
