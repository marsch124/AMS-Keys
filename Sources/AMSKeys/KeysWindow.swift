import SwiftUI

/// The small rounded box with a key in it.
public struct KeyCap: View {
    let label: String?
    public init(_ label: String?) { self.label = label }
    public var body: some View {
        if let label {
            Text(label).font(.caption.monospaced()).foregroundStyle(.secondary)
                .padding(.horizontal, 4).padding(.vertical, 1)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(.secondary.opacity(0.5)))
                .accessibilityLabel("Key \(label)")
        } else {
            Text("no key").font(.caption).foregroundStyle(.tertiary)
        }
    }
}

/// The "All keys" window. The key sits right after its words (the words' column is as wide as the longest
/// one in that column), so the eye does not have to travel. Footer: how to change a key, Open Settings,
/// Help (the app's "How it works"), and Done.
public struct KeysWindow: View {
    let groups: [KeysGroup]
    let tint: Color
    let openSettings: (() -> Void)?
    let openHelp: () -> Void
    let done: () -> Void

    public init(groups: [KeysGroup], tint: Color,
                openSettings: @escaping () -> Void, openHelp: @escaping () -> Void, done: @escaping () -> Void) {
        self.groups = groups; self.tint = tint
        self.openSettings = openSettings; self.openHelp = openHelp; self.done = done
    }

    /// For an app whose keys are fixed (no Settings › Keys page): no "Change a key" note and no Open Settings button.
    public init(groups: [KeysGroup], tint: Color, openHelp: @escaping () -> Void, done: @escaping () -> Void) {
        self.groups = groups; self.tint = tint
        self.openSettings = nil; self.openHelp = openHelp; self.done = done
    }

    @State private var query = ""
    @FocusState private var searching: Bool

    /// Each card its own colour (no teal), in this order.
    private static let palette: [Color] = [.green, .blue, .red, .purple, .orange, .pink, .indigo, .gray]

    private func card(_ g: KeysGroup, colour: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(g.title).font(.headline).foregroundStyle(colour)
            Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 2) {
                ForEach(g.rows) { r in
                    GridRow {
                        Image(systemName: r.symbol).frame(width: 18).foregroundStyle(.secondary)
                        Text(r.title).font(.callout).lineLimit(1)
                        KeyCap(r.key)
                    }
                    .accessibilityIdentifier("keys-row-\(r.id)")
                }
            }
        }
        .padding(.horizontal, 10).padding(.top, 4).padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(.background))
        .accessibilityIdentifier("keys-card-\(g.title)")
    }

    private func column(_ gs: [KeysGroup]) -> some View {
        VStack(spacing: 8) {
            ForEach(gs) { g in
                let i = groups.firstIndex(where: { $0.title == g.title }) ?? 0
                card(g, colour: Self.palette[i % Self.palette.count])
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    public var body: some View {
        // Balance on the full list, so the cards do not jump while typing.
        let all = KeysLayout.columns(groups)
        let shown = Set(KeysLayout.filter(groups, query: query).map(\.title))
        let visible = KeysLayout.filter(groups, query: query)
        let left = visible.filter { g in all.0.contains { $0.title == g.title } }
        let right = visible.filter { g in all.1.contains { $0.title == g.title } }
        VStack(alignment: .leading, spacing: 8) {
            Text("All keys").font(.title3.bold())
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search keys", text: $query).textFieldStyle(.plain).focused($searching)
                    .accessibilityIdentifier("keys-search")
                if !query.isEmpty {
                    Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                        .buttonStyle(.plain).foregroundStyle(.secondary).accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 8).fill(.background))
            if shown.isEmpty {
                Text("No key matches “\(query)”").foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 120).accessibilityIdentifier("keys-none")
            } else {
                HStack(alignment: .top, spacing: 10) { column(left); column(right) }
            }
            Spacer(minLength: 0)
            Divider()
            HStack(spacing: 8) {
                if let openSettings {
                    Text("Change a key in Settings › Keys").font(.callout).foregroundStyle(.secondary)
                    Button { openSettings() } label: { Label("Open Settings", systemImage: "gearshape") }
                        .accessibilityIdentifier("keys-open-settings")
                }
                Button { openHelp() } label: { Label("Help", systemImage: "questionmark.circle") }
                    .accessibilityIdentifier("keys-help")
                Spacer()
                Button("Done") { done() }
                    .buttonStyle(.borderedProminent).tint(tint)
                    .keyboardShortcut(.defaultAction).accessibilityIdentifier("keys-done")
            }
        }
        .padding(12).frame(minWidth: 680, minHeight: 520)
        .background(Color.gray.opacity(0.12))
        .onAppear { searching = true }
        #if os(macOS)
        .onExitCommand { done() }
        #endif
        .accessibilityIdentifier("keys-sheet")
    }
}
