import AppKit
import SwiftUI

/// One row of the ⌘K switcher: a conversation to open, a project to work
/// in, or a command to run.
struct QuickSwitcherItem: Identifiable {
    enum Target {
        case conversation(SidebarConversation)
        case project(SidebarProject)
        case command(QuickCommand)
    }

    enum Section: String {
        case commands = "Commands", conversations = "Conversations", projects = "Projects", history = "History"
    }

    let target: Target
    let section: Section

    var id: String {
        switch target {
        case .conversation(let conversation): return conversation.id.uuidString
        case .project(let project): return "project:" + project.id
        case .command(let command): return "command:" + command.rawValue
        }
    }

    /// The line under the title: project, provider and status for a
    /// conversation, the parent folder for a project.
    @MainActor var detail: String {
        switch target {
        case .conversation(let conversation):
            let session = conversation.session
            return "\(ProjectRecord(path: session.projectPath).name) · \(session.agent.title) · \(conversation.status)"
        case .project(let project):
            if project.project.isChats { return "Without a project" }
            return project.project.url.deletingLastPathComponent().path
                .replacingOccurrences(of: FileManager.default.homeDirectoryForCurrentUser.path, with: "~")
        case .command(let command):
            return command.shortcut ?? "Command"
        }
    }

    var detailIsPath: Bool {
        if case .project(let project) = target { return !project.project.isChats }
        return false
    }

    /// A label is set in capitals; a path is shown exactly as written.
    @MainActor var shownDetail: String { detailIsPath ? detail : detail.uppercased() }
}

/// The highlight belongs to a row, not a position: a list that re-sorts
/// while the switcher is open never hands it to another conversation.
enum QuickSwitcherSelection {
    /// The chosen row while it is listed, otherwise the first.
    static func index(of id: String?, in items: [QuickSwitcherItem]) -> Int? {
        guard !items.isEmpty else { return nil }
        return id.flatMap { id in items.firstIndex { $0.id == id } } ?? 0
    }

    /// Where a step of the arrow keys lands, held at either end.
    static func moved(from id: String?, by step: Int, in items: [QuickSwitcherItem]) -> String? {
        guard let current = index(of: id, in: items) else { return nil }
        return items[max(0, min(items.count - 1, current + step))].id
    }
}

/// The pointer takes the highlight only once it has moved. Rows that open
/// or slide beneath a pointer at rest leave the keyboard's choice alone.
struct PointerIntent {
    private var restingAt: CGPoint

    init(at location: CGPoint) { restingAt = location }

    /// The rows changed beneath the pointer where it now stands.
    mutating func rowsChanged(pointer: CGPoint) { restingAt = pointer }

    func follows(pointer: CGPoint) -> Bool { pointer != restingAt }
}

/// What ⌘K lists, matched as the sidebar's search matches. Active work comes
/// first, by urgency and then recency, then projects, and once something is
/// typed, earlier conversations. Within each part a match in the title or
/// name leads, and whatever is already on screen comes last.
@MainActor
enum QuickSwitcherList {
    static func items(_ snapshot: SidebarSnapshot, query: String, onScreen: Set<UUID>,
                      currentProject: String, commands: [QuickCommand] = QuickCommand.allCases,
                      limit: Int = 60) -> [QuickSwitcherItem] {
        let terms = query.split(whereSeparator: \.isWhitespace).map(String.init)
        func matches(_ text: String) -> Bool { terms.allSatisfy { text.localizedCaseInsensitiveContains($0) } }
        func ranked<Row>(_ rows: [Row], name: (Row) -> String, shown: (Row) -> Bool) -> [Row] {
            func rank(_ row: Row) -> Int { (shown(row) ? 2 : 0) + (!terms.isEmpty && matches(name(row)) ? 0 : 1) }
            return rows.enumerated()
                .sorted { (rank($0.element), $0.offset) < (rank($1.element), $1.offset) }
                .map(\.element)
        }
        let active = SidebarActivity.allCases.filter { $0 != .history }.flatMap { snapshot.conversations(in: $0) }
        // A project is listed for its own name or path, not for a match inside it.
        let projects = snapshot.projects.filter { !snapshot.isSearching || matches($0.project.path) }
        // A command is listed only when asked for by name, and then first:
        // typing "shared" means the shared chat.
        var items = terms.isEmpty ? [] : commands.filter { matches($0.rawValue) }
            .map { QuickSwitcherItem(target: .command($0), section: .commands) }
        items += ranked(active, name: \.session.displayTitle, shown: { onScreen.contains($0.id) })
            .map { QuickSwitcherItem(target: .conversation($0), section: .conversations) }
        items += ranked(projects, name: \.project.name, shown: { $0.id == currentProject })
            .map { QuickSwitcherItem(target: .project($0), section: .projects) }
        if snapshot.isSearching {
            items += ranked(snapshot.conversations(in: .history), name: \.session.displayTitle,
                            shown: { onScreen.contains($0.id) })
                .map { QuickSwitcherItem(target: .conversation($0), section: .history) }
        }
        return Array(items.prefix(limit))
    }
}

/// ⌘K: type part of a conversation's title, a project or a provider, move
/// with the arrow keys and open with Return. Escape, ⌘K or a click outside
/// closes it.
@MainActor
struct QuickSwitcher: View {
    @ObservedObject var model: HostModel
    let onOpen: (QuickSwitcherItem.Target) -> Void
    let onClose: () -> Void

    @State private var query = ""
    @State private var selectedID: String?
    @State private var pointer = PointerIntent(at: NSEvent.mouseLocation)

    private static let rowHeight: CGFloat = 54
    private static let headingHeight: CGFloat = 30
    private static let listHeight: CGFloat = 384

    var body: some View {
        let snapshot = SidebarSnapshot(projects: model.projects, sessions: model.allLiveSessions,
            profileID: model.selectedProfileID, attention: model.attention, query: query)
        let items = QuickSwitcherList.items(snapshot, query: query, onScreen: Set(model.visibleSessions.map(\.id)),
                                            currentProject: model.workingDirectory.path)
        let selected = QuickSwitcherSelection.index(of: selectedID, in: items)
        ZStack(alignment: .top) {
            HostTheme.charcoal.opacity(0.24)
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
                .accessibilityHidden(true)
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(HostTheme.icon(.toolbar))
                        .foregroundStyle(HostTheme.graphite)
                    // The keys read the selection when pressed, not as of the last redraw.
                    QuickSwitcherSearchField(
                        text: $query,
                        onMove: { step in
                            selectedID = QuickSwitcherSelection.moved(from: selectedID, by: step, in: items)
                        },
                        onOpen: {
                            if let index = QuickSwitcherSelection.index(of: selectedID, in: items) {
                                onOpen(items[index].target)
                            }
                        },
                        onCancel: onClose
                    )
                }
                .padding(.horizontal, 16)
                .frame(height: 52)
                .overlay(alignment: .bottom) { Rectangle().fill(HostTheme.borderSubtle).frame(height: 1) }
                results(items, selected: selected)
                hints
            }
            .frame(width: 560)
            .background(HostTheme.raised, in: RoundedRectangle(cornerRadius: HostTheme.overlayRadius))
            .overlay { RoundedRectangle(cornerRadius: HostTheme.overlayRadius).strokeBorder(HostTheme.border, lineWidth: 1) }
            .shadow(color: .black.opacity(0.22), radius: 28, y: 10)
            .padding(.top, 88)
        }
        .onChange(of: query) { _ in selectedID = nil }
        .onChange(of: items.map(\.id)) { _ in pointer.rowsChanged(pointer: NSEvent.mouseLocation) }
    }

    @ViewBuilder
    private func results(_ items: [QuickSwitcherItem], selected: Int?) -> some View {
        if items.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("No matches")
                    .font(HostTheme.serif(.name))
                Text("Try a project, conversation title or provider.")
                    .font(HostTheme.serif(.body))
                    .foregroundStyle(HostTheme.graphite)
            }
            .foregroundStyle(HostTheme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        } else {
            ScrollViewReader { scroll in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            if Self.startsSection(index, in: items) {
                                Text(item.section.rawValue.uppercased())
                                    .font(HostTheme.utility(.small))
                                    .tracking(0.3)
                                    .foregroundStyle(HostTheme.graphite)
                                    .padding(.horizontal, 12)
                                    .padding(.bottom, 6)
                                    .frame(height: Self.headingHeight, alignment: .bottomLeading)
                            }
                            Button { onOpen(item.target) } label: {
                                QuickSwitcherRow(item: item, isSelected: index == selected)
                                    .frame(height: Self.rowHeight)
                            }
                            .buttonStyle(HoverButtonStyle())
                            .onHover { inside in
                                if inside, pointer.follows(pointer: NSEvent.mouseLocation) { selectedID = item.id }
                            }
                            .id(item.id)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                }
                .frame(height: min(Self.listHeight, contentHeight(items)))
                .onChange(of: selected) { index in
                    guard let index, items.indices.contains(index) else { return }
                    scroll.scrollTo(items[index].id)
                }
            }
        }
    }

    private var hints: some View {
        HStack(spacing: 16) {
            Text("↑ ↓ MOVE")
            Text("↩ OPEN")
            Text("ESC CLOSE")
            Spacer()
        }
        .font(HostTheme.utility(.small))
        .tracking(0.2)
        .foregroundStyle(HostTheme.graphite)
        .padding(.horizontal, 16)
        .frame(height: 32)
        .overlay(alignment: .top) { Rectangle().fill(HostTheme.borderSubtle).frame(height: 1) }
        .accessibilityHidden(true)
    }

    private static func startsSection(_ index: Int, in items: [QuickSwitcherItem]) -> Bool {
        index == 0 || items[index - 1].section != items[index].section
    }

    /// The list hugs its rows up to a fixed height, then scrolls.
    private func contentHeight(_ items: [QuickSwitcherItem]) -> CGFloat {
        let headings = items.indices.filter { Self.startsSection($0, in: items) }.count
        return CGFloat(headings) * Self.headingHeight + CGFloat(items.count) * Self.rowHeight + 8
    }
}

@MainActor
private struct QuickSwitcherRow: View {
    let item: QuickSwitcherItem
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            mark.frame(width: 16)
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(HostTheme.serif(.body))
                    .lineLimit(1)
                Text(item.shownDetail)
                    .font(item.detailIsPath ? HostTheme.serif(.small) : HostTheme.utility(.small))
                    .foregroundStyle(HostTheme.graphite)
                    .lineLimit(1)
                    .truncationMode(item.detailIsPath ? .head : .tail)
            }
            Spacer(minLength: 8)
            if needsAttention { AttentionPixel() }
        }
        .foregroundStyle(HostTheme.ink)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(isSelected ? HostTheme.paperDeep : Color.clear,
                    in: RoundedRectangle(cornerRadius: HostTheme.controlRadius))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(item.detail)")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    @ViewBuilder
    private var mark: some View {
        switch item.target {
        case .conversation(let conversation):
            Circle().fill(conversation.session.agent.tint).frame(width: 7, height: 7)
        case .project:
            Image(systemName: "folder")
                .font(HostTheme.icon(.inline))
                .foregroundStyle(HostTheme.graphite)
        case .command:
            Image(systemName: "command")
                .font(HostTheme.icon(.inline))
                .foregroundStyle(HostTheme.graphite)
        }
    }

    private var title: String {
        switch item.target {
        case .conversation(let conversation): return conversation.session.displayTitle
        case .project(let project): return project.project.name
        case .command(let command): return command.rawValue
        }
    }

    private var needsAttention: Bool {
        switch item.target {
        case .conversation(let conversation): return conversation.activity.asksForYou
        case .project(let project): return project.attentionCount > 0
        case .command: return false
        }
    }
}

/// The switcher's search field. Its arrow keys, Return and Escape move and
/// open the list rather than edit the text: SwiftUI's own key handlers need
/// macOS 14, and the app runs on 13.
private struct QuickSwitcherSearchField: NSViewRepresentable {
    @Binding var text: String
    let onMove: (Int) -> Void
    let onOpen: () -> Void
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> QuickSwitcherField {
        let field = QuickSwitcherField()
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none
        field.font = HostTheme.serifNS(.name)
        field.textColor = HostTheme.inkNS
        field.placeholderAttributedString = NSAttributedString(string: "Jump to a conversation or project, or run a command",
            attributes: [.font: HostTheme.serifNS(.name), .foregroundColor: HostTheme.nsGraphite])
        field.cell?.usesSingleLineMode = true
        field.cell?.isScrollable = true
        field.setAccessibilityLabel("Jump to a conversation or project, or run a command")
        field.delegate = context.coordinator
        field.stringValue = text
        return field
    }

    func updateNSView(_ field: QuickSwitcherField, context: Context) {
        context.coordinator.parent = self
        if field.stringValue != text { field.stringValue = text }
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: QuickSwitcherSearchField

        init(_ parent: QuickSwitcherSearchField) { self.parent = parent }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            parent.text = field.stringValue
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            switch selector {
            case #selector(NSResponder.moveUp(_:)): parent.onMove(-1)
            case #selector(NSResponder.moveDown(_:)): parent.onMove(1)
            case #selector(NSResponder.insertNewline(_:)):
                // Return confirms an input method's composition first.
                if textView.hasMarkedText() { return false }
                parent.onOpen()
            case #selector(NSResponder.cancelOperation(_:)): parent.onCancel()
            default: return false
            }
            return true
        }
    }
}

/// Takes the keyboard as soon as it is on screen.
final class QuickSwitcherField: NSTextField {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, self.window === window else { return }
            window.makeFirstResponder(self)
        }
    }
}

/// ⌘K reaches the switcher through a local key monitor, not a SwiftUI
/// shortcut: SwiftUI can match a plain ⌘K to Workspace tools' ⌘⇧K, and
/// which of the two wins changes from one launch to the next.
@MainActor
final class QuickSwitcherShortcut {
    private let toggle: @MainActor () -> Void
    private var monitor: Any?

    init(toggle: @escaping @MainActor () -> Void) {
        self.toggle = toggle
    }

    deinit {
        if let monitor { NSEvent.removeMonitor(monitor) }
    }

    func install() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return self.handle(event)
        }
    }

    /// Takes exactly ⌘K, Caps Lock or not, in a window with no sheet or
    /// modal panel in front of it. Every other key passes through.
    func handle(_ event: NSEvent) -> NSEvent? {
        guard Self.isCommandK(event), NSApp.modalWindow == nil, let window = event.window,
              window.attachedSheet == nil, window.sheetParent == nil else { return event }
        toggle()
        return nil
    }

    static func isCommandK(_ event: NSEvent) -> Bool {
        event.type == .keyDown
            && event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command
            && event.charactersIgnoringModifiers?.lowercased() == "k"
    }
}
