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
