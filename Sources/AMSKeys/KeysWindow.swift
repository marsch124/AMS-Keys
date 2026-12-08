import SwiftUI

/// The words of the window itself, so an app in another language can set its own: `.keysLabels(.swedish)`.
public struct KeysLabels: Equatable {
    public var title, search, none, clear, changeNote, openSettings, help, done: String
    public init(title: String, search: String, none: String, clear: String, changeNote: String, openSettings: String, help: String, done: String) {
        self.title = title; self.search = search; self.none = none; self.clear = clear
        self.changeNote = changeNote; self.openSettings = openSettings; self.help = help; self.done = done
    }
    public static let english = KeysLabels(title: "All keys", search: "Search keys", none: "No key matches", clear: "Clear search",
                                           changeNote: "Change a key in Settings › Keys", openSettings: "Open Settings", help: "Help", done: "Done")
    public static let swedish = KeysLabels(title: "Alla tangenter", search: "Sök tangenter", none: "Ingen tangent matchar", clear: "Rensa sökningen",
                                           changeNote: "Ändra en tangent i Inställningar › Tangenter", openSettings: "Öppna Inställningar", help: "Hjälp", done: "Klar")
}

private struct KeysLabelsKey: EnvironmentKey { static let defaultValue = KeysLabels.english }
public extension EnvironmentValues {
    var keysLabels: KeysLabels {
        get { self[KeysLabelsKey.self] }
        set { self[KeysLabelsKey.self] = newValue }
    }
}
public extension View {
    func keysLabels(_ labels: KeysLabels) -> some View { environment(\.keysLabels, labels) }
}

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

    /// The one rule for every app: the cursor starts in the search field; Tab goes to Open Settings (only when
    /// the app has it), Tab again to Help. Enter = Done, Escape closes.
    public static func tabOrder(hasSettings: Bool) -> [String] {
        ["keys-search"] + (hasSettings ? ["keys-open-settings"] : []) + ["keys-help"]
    }

    @Environment(\.keysLabels) private var labels
    @State private var query = ""
    @FocusState private var searching: Bool
    #if !os(macOS)
    @State private var room: CGFloat = 0   // the page's width inside its edge, measured
    #endif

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
        // 1.1.2: a name on a container must say "contain", or it replaces the names of everything inside it
        // (a screen test then finds no "keys-row-…").
        .accessibilityElement(children: .contain)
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

    #if !os(macOS)
    /// iPhone and iPad (1.1.1): in a room as wide as the Mac window the two columns stand exactly as on the Mac. In a
    /// narrower room they stay two only when every line fits whole; else the cards go one under the other, in their order.
    private func cards(left: [KeysGroup], right: [KeysGroup]) -> some View {
        // 1.1.3: the room is measured, not guessed. Under 440 points (every iPhone) it is one column, always.
        Group {
            if room >= KeysLayout.wideRoom {
                HStack(alignment: .top, spacing: 10) { column(left); column(right) }
            } else if room >= 440 {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 10) { column(left); column(right) }
                    column(left + right)
                }
            } else {
                column(left + right)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }
    #endif

    private var doneButton: some View {
        Button(labels.done) { done() }
            .buttonStyle(.borderedProminent).tint(tint)
            .keyboardShortcut(.defaultAction).accessibilityIdentifier("keys-done")
    }

    @ViewBuilder private var changeNote: some View {
        if openSettings != nil { Text(labels.changeNote).font(.callout).foregroundStyle(.secondary) }
    }

    @ViewBuilder private var footerButtons: some View {
        if let openSettings {
            Button { openSettings() } label: { Label(labels.openSettings, systemImage: "gearshape") }
                .accessibilityIdentifier("keys-open-settings").keysTabStop()
        }
        Button { openHelp() } label: { Label(labels.help, systemImage: "questionmark.circle") }
            .accessibilityIdentifier("keys-help").keysTabStop()
    }

    /// One row: the note, Open Settings, Help, and Done at the right. On an iPhone or iPad too narrow for that row,
    /// the note stands above the buttons.
    @ViewBuilder private var footer: some View {
        let row = HStack(spacing: 8) { changeNote; footerButtons; Spacer(); doneButton }
        #if os(macOS)
        row
        #else
        ViewThatFits(in: .horizontal) {
            row
            VStack(alignment: .leading, spacing: 6) {
                changeNote
                HStack(spacing: 8) { footerButtons; Spacer(); doneButton }
            }
        }
        #endif
    }

    public var body: some View {
        // Balance on the full list, so the cards do not jump while typing.
        let all = KeysLayout.columns(groups)
        let shown = Set(KeysLayout.filter(groups, query: query).map(\.title))
        let visible = KeysLayout.filter(groups, query: query)
        let left = visible.filter { g in all.0.contains { $0.title == g.title } }
        let right = visible.filter { g in all.1.contains { $0.title == g.title } }
        VStack(alignment: .leading, spacing: 8) {
            Text(labels.title).font(.title3.bold())
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(labels.search, text: $query).textFieldStyle(.plain).focused($searching)
                    .accessibilityIdentifier("keys-search")
                if !query.isEmpty {
                    Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                        .buttonStyle(.plain).foregroundStyle(.secondary).accessibilityLabel(labels.clear)
                }
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 8).fill(.background))
            if shown.isEmpty {
                Text("\(labels.none) “\(query)”").foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 120).accessibilityIdentifier("keys-none")
            } else {
                #if os(macOS)
                HStack(alignment: .top, spacing: 10) { column(left); column(right) }
                #else
                // iPhone and iPad: the cards scroll when they are taller than their room (they bounce only then).
                ScrollView { cards(left: left, right: right) }.scrollBounceBehavior(.basedOnSize)
                #endif
            }
            Spacer(minLength: 0)
            Divider()
            footer
        }
        #if os(macOS)
        .padding(12).frame(minWidth: KeysLayout.macWidth, minHeight: 520)
        #else
        // 1.1.1: no fixed width here. On an upright iPad beside a side bar the room is about 510 points; a page held
        // at 680 lay under the side bar on the left and was cut on the right.
        .padding(KeysLayout.edge).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        #endif
        .background(Color.gray.opacity(0.12))
        #if !os(macOS)
        .background(GeometryReader { g in Color.clear.onAppear { room = g.size.width - 2 * KeysLayout.edge }
            .onChange(of: g.size.width) { _, w in room = w - 2 * KeysLayout.edge } })
        #endif
        .onAppear { searching = true }
        #if os(macOS)
        .onExitCommand { done() }
        #endif
        .accessibilityElement(children: .contain)   // 1.1.2: else "keys-search", "keys-done", "keys-help" are not found
        .accessibilityIdentifier("keys-sheet")
    }
}

private extension View {
    /// On the Mac, Tab only reaches buttons when "Full keyboard access" is on; this makes it so for this window always.
    @ViewBuilder func keysTabStop() -> some View {
        #if os(macOS)
        self.focusable(true)
        #else
        self
        #endif
    }
}
