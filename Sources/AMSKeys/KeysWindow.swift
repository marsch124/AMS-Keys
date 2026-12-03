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
    let openSettings: () -> Void
    let openHelp: () -> Void
    let done: () -> Void

    public init(groups: [KeysGroup], tint: Color,
                openSettings: @escaping () -> Void, openHelp: @escaping () -> Void, done: @escaping () -> Void) {
        self.groups = groups; self.tint = tint
        self.openSettings = openSettings; self.openHelp = openHelp; self.done = done
    }

    private func column(_ gs: [KeysGroup]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(gs) { g in
                VStack(alignment: .leading, spacing: 2) {
                    Text(g.title).font(.headline).foregroundStyle(tint)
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
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    public var body: some View {
        let (left, right) = KeysLayout.columns(groups)
        VStack(alignment: .leading, spacing: 8) {
            Text("All keys").font(.title3.bold())
            HStack(alignment: .top, spacing: 24) { column(left); column(right) }
            Divider()
            HStack(spacing: 8) {
                Text("Change a key in Settings › Keys").font(.callout).foregroundStyle(.secondary)
                Button { openSettings() } label: { Label("Open Settings", systemImage: "gearshape") }
                    .accessibilityIdentifier("keys-open-settings")
                Button { openHelp() } label: { Label("Help", systemImage: "questionmark.circle") }
                    .accessibilityIdentifier("keys-help")
                Spacer()
                Button("Done") { done() }
                    .buttonStyle(.borderedProminent).tint(tint)
                    .keyboardShortcut(.defaultAction).accessibilityIdentifier("keys-done")
            }
        }
        .padding(12).frame(minWidth: 640)
        #if os(macOS)
        .onExitCommand { done() }
        #endif
        .accessibilityIdentifier("keys-sheet")
    }
}
