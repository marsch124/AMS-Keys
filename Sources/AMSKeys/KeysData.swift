import Foundation

/// One line in the window: a symbol, the words, and the key (nil = no key set).
public struct KeysRow: Identifiable, Equatable {
    public let id: String
    public let symbol: String
    public let title: String
    public let key: String?
    public init(id: String, symbol: String, title: String, key: String?) {
        self.id = id; self.symbol = symbol; self.title = title; self.key = key
    }
}

/// A heading with its lines ("Mail", "Go", "View", "Help").
public struct KeysGroup: Identifiable, Equatable {
    public var id: String { title }
    public let title: String
    public let rows: [KeysRow]
    public init(title: String, rows: [KeysRow]) { self.title = title; self.rows = rows }
}

public enum KeysLayout {
    /// The Mac window is at least this wide; `edge` is the space around the page.
    public static let macWidth: CGFloat = 680
    public static let edge: CGFloat = 12
    /// The room the cards have in a window as wide as the Mac's. On iPhone and iPad a room at least this wide shows the
    /// two columns as on the Mac; a narrower one shows two only when every line fits whole, else one column.
    public static let wideRoom: CGFloat = macWidth - 2 * edge

    /// Splits the groups into two columns with about the same number of lines (a group is never cut).
    public static func columns(_ groups: [KeysGroup]) -> ([KeysGroup], [KeysGroup]) {
        let total = groups.reduce(0) { $0 + $1.rows.count + 2 }   // +2 = the heading's height
        var left: [KeysGroup] = [], used = 0
        for g in groups {
            let size = g.rows.count + 2
            // Stay left while the left column is not yet past half — or empty.
            if left.isEmpty || used + size / 2 <= total / 2 { left.append(g); used += size } else { break }
        }
        return (left, Array(groups.dropFirst(left.count)))
    }
}

public extension KeysLayout {
    /// Keeps the rows that match what was typed: every typed word must start a word of the title, or sit inside
    /// the title, or be the key itself. Groups left with no row disappear. An empty query keeps everything.
    static func filter(_ groups: [KeysGroup], query: String) -> [KeysGroup] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        if words.isEmpty { return groups }
        func matches(_ r: KeysRow) -> Bool {
            let title = r.title.lowercased(), key = (r.key ?? "").lowercased()
            let tw = title.split(separator: " ").map(String.init)
            return words.allSatisfy { w in tw.contains { $0.hasPrefix(w) } || title.contains(w) || key == w }
        }
        return groups.compactMap { g in
            let rows = g.rows.filter(matches)
            return rows.isEmpty ? nil : KeysGroup(title: g.title, rows: rows)
        }
    }
}
