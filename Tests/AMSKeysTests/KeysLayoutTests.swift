import XCTest
@testable import AMSKeys

final class KeysLayoutTests: XCTestCase {
    private func g(_ t: String, _ n: Int) -> KeysGroup {
        KeysGroup(title: t, rows: (0..<n).map { KeysRow(id: "\(t)\($0)", symbol: "star", title: "x", key: "A") })
    }
    func testTwoColumnsKeepGroupsWholeAndBalanced() {
        let (l, r) = KeysLayout.columns([g("Mail", 16), g("Go", 13), g("View", 2), g("Help", 3)])
        XCTAssertEqual(l.map(\.title), ["Mail"])
        XCTAssertEqual(r.map(\.title), ["Go", "View", "Help"])
    }
    func testOneGroupStaysLeft() {
        let (l, r) = KeysLayout.columns([g("Keys", 5)])
        XCTAssertEqual(l.count, 1); XCTAssertTrue(r.isEmpty)
    }
}
