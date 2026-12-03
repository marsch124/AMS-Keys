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

    func testFilterByWordAndKey() {
        let gs = [KeysGroup(title: "Mail", rows: [KeysRow(id: "a", symbol: "x", title: "Reply to all", key: "⇧R"),
                                                  KeysRow(id: "b", symbol: "x", title: "Archive", key: "A")]),
                  KeysGroup(title: "Go", rows: [KeysRow(id: "c", symbol: "x", title: "Search", key: "/")])]
        XCTAssertEqual(KeysLayout.filter(gs, query: "ar").flatMap(\.rows).map(\.id), ["b", "c"])   // Archive, Search
        XCTAssertEqual(KeysLayout.filter(gs, query: "all").flatMap(\.rows).map(\.id), ["a"])
        XCTAssertEqual(KeysLayout.filter(gs, query: "/").flatMap(\.rows).map(\.id), ["c"])
        XCTAssertTrue(KeysLayout.filter(gs, query: "zzz").isEmpty)
        XCTAssertEqual(KeysLayout.filter(gs, query: "  ").count, 2)
    }
}

final class KeysTabOrderTests: XCTestCase {
    func testTabOrderSameEverywhere() {
        XCTAssertEqual(KeysWindow.tabOrder(hasSettings: true), ["keys-search", "keys-open-settings", "keys-help"])
        XCTAssertEqual(KeysWindow.tabOrder(hasSettings: false), ["keys-search", "keys-help"])
    }
}
