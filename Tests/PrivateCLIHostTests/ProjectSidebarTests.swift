import AppKit
import SwiftUI
import Vision
import XCTest
@testable import PrivateCLIHost

@MainActor
final class ProjectSidebarTests: XCTestCase {
    func testActiveWorkSpansProjectsAndKeepsHistoryAndOtherProfilesOut() {
        let first = ProjectRecord(path: "/work/Atlas")
        let second = ProjectRecord(path: "/work/Beacon")
        let waiting = TerminalSession(agent: .claude, projectPath: first.path, title: "Design review")
        let attention = TerminalSession(agent: .codex, projectPath: second.path, title: "Fix navigation")
        let queued = TerminalSession(agent: .hermes, projectPath: first.path, title: "Check copy")
        queued.markQueued()
        let restored = TerminalSession(agent: .codex, projectPath: first.path, title: "Earlier discussion",
                                       pendingResumeID: UUID().uuidString)
        let otherProfile = TerminalSession(agent: .claude, projectPath: second.path, title: "Private work", profileID: "other")
        let stopped = TerminalSession(agent: .codex, projectPath: second.path, title: "Stopped work")
        stopped.markQueued()
        stopped.stop()
        let snapshot = SidebarSnapshot(projects: [first, second],
            sessions: [waiting, attention, queued, restored, otherProfile, stopped], profileID: "default",
            attention: [attention.id: "", restored.id: "Old notification", stopped.id: "Old notification"])

        XCTAssertEqual(snapshot.activeCount, 3)
        XCTAssertEqual(snapshot.conversations(in: .ready).map(\.id), [attention.id])
        XCTAssertEqual(snapshot.conversations(in: .queued).map(\.id), [queued.id])
        XCTAssertEqual(snapshot.conversations(in: .idle).map(\.id), [waiting.id])
        XCTAssertEqual(Set(snapshot.conversations(in: .history).map(\.id)), [restored.id, stopped.id])
        XCTAssertEqual(snapshot.projects.map { $0.active.count }, [2, 1])
        XCTAssertEqual(snapshot.projects.map(\.attentionCount), [0, 1])
        XCTAssertFalse(snapshot.conversations.contains { $0.id == otherProfile.id })
    }

    func testSearchFindsProjectProviderAndEarlierConversationAcrossProjects() {
        let first = ProjectRecord(path: "/clients/north/Atlas")
        let second = ProjectRecord(path: "/clients/south/Atlas")
        let empty = ProjectRecord(path: "/clients/Empty project")
        let firstSession = TerminalSession(agent: .claude, projectPath: first.path, title: "Landing page")
        let history = TerminalSession(agent: .codex, projectPath: second.path, title: "Keyboard navigation",
                                      pendingResumeID: UUID().uuidString)
        func search(_ query: String) -> SidebarSnapshot {
            SidebarSnapshot(projects: [first, second, empty], sessions: [firstSession, history],
                            profileID: "default", attention: [:], query: query)
        }
        XCTAssertEqual(search("  SOUTH   CoDeX keyboard ").conversations.map(\.id), [history.id])
        XCTAssertEqual(search("keyboard").projects.map(\.id), [second.path])
        XCTAssertEqual(search("ATLAS").projects.count, 2, "Same-name folders keep distinct paths")
        XCTAssertEqual(search("ATLAS").projects.compactMap(\.parentPath), ["/clients/north", "/clients/south"])
        XCTAssertEqual(search("empty").projects.map(\.id), [empty.path], "A project with no sessions is still searchable")
        XCTAssertTrue(search("unmatched").projects.isEmpty)
        XCTAssertFalse(search(" \n ").isSearching)
        XCTAssertEqual(search(" \n ").projects.count, 3)
        XCTAssertEqual(search("keyboard").activeCount, 1, "The navigation count describes all active work")
    }

    func testCrossProjectSelectionOpensTheExactProviderWithoutChangingRecency() throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let model = fixture.model
        let first = model.currentWorkspace.createConversation(for: .claude, title: "First project")
        model.openWorkspace(fixture.projects[1])
        let target = model.currentWorkspace.restoreConversation(for: .codex, title: "Review in another project",
            conversationID: UUID().uuidString, selected: false, updatedAt: Date(timeIntervalSince1970: 10))
        model.selectLiveSession(first)
        XCTAssertEqual(model.currentSession.id, first.id)
        XCTAssertEqual(model.workingDirectory.path, first.projectPath)
        model.isSplit = true
        model.selectLiveSession(target)
        XCTAssertEqual(model.workingDirectory.path, target.projectPath)
        XCTAssertEqual(model.selected, .codex)
        XCTAssertEqual(model.currentSession.id, target.id)
        XCTAssertTrue(model.isSelected(target))
        XCTAssertEqual(target.conversationUpdatedAt, Date(timeIntervalSince1970: 10))
        XCTAssertEqual(target.state, .idle, "Selection lets the host resume only when the pane is shown")

        let unknown = TerminalSession(agent: .hermes, projectPath: fixture.root.path, title: "Not in the model")
        model.selectLiveSession(unknown)
        XCTAssertEqual(model.currentSession.id, target.id, "Unknown sessions must not change projects")
    }

    func testSidebarNavigationPersistsAndRevealsSelectedHistory() throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let session = fixture.model.currentWorkspace.restoreConversation(for: .claude, title: "Earlier conversation",
            conversationID: UUID().uuidString, selected: true)
        fixture.model.sidebarNavigation.mode = .projects
        fixture.model.sidebarNavigation.reveal(session)
        let restored = HostModel(defaults: fixture.defaults, profileBase: fixture.root.appendingPathComponent("data"))
        XCTAssertEqual(restored.sidebarNavigation.mode, .projects)
        XCTAssertTrue(restored.sidebarNavigation.expandedProjects.contains(session.projectPath))
        XCTAssertTrue(restored.sidebarNavigation.expandedHistory.contains(session.projectPath))
    }

    func testSidebarUpdatesOnSessionStateWithoutTriggeringSelectionEffects() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        fixture.defaults.set([
            ["project": fixture.projects[1].path, "agent": "codex", "conversation": UUID().uuidString,
             "title": "Background work", "selected": false] as [String: Any]
        ], forKey: "PrivateCLIHostRestorableSessions")
        fixture.model.restoreSessions()
        let session = try XCTUnwrap(fixture.model.allLiveSessions.first)
        let selectionRevision = fixture.model.sessionRevision
        let sidebarRevision = fixture.model.sidebarRevision
        session.markQueued()
        try await waitUntil { fixture.model.sidebarRevision > sidebarRevision }
        XCTAssertEqual(fixture.model.sessionRevision, selectionRevision)
        XCTAssertEqual(SidebarActivity.classify(session, attention: nil), .queued)
        let queuedRevision = fixture.model.sidebarRevision
        fixture.model.stopLiveSession(session)
        try await waitUntil { fixture.model.sidebarRevision > queuedRevision }
        XCTAssertEqual(SidebarActivity.classify(session, attention: nil), .history)
        XCTAssertEqual(fixture.model.workingDirectory.path, fixture.projects[0].path)
    }

    func testWorkingSessionMovesToWaitingAndAttentionWithoutLosingItsProject() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let session = fixture.model.currentWorkspace.createConversation(for: .claude, title: "Running work")
        session.launch(.run, in: fixture.projects[0])
        try await waitUntil { session.terminal.activity.outputAge() != nil }
        session.terminal.activity.markOutput()
        _ = session.updateActivity(now: Date())
        XCTAssertEqual(SidebarActivity.classify(session, attention: nil), .working)
        _ = session.updateActivity(now: Date().addingTimeInterval(4))
        XCTAssertEqual(SidebarActivity.classify(session, attention: nil), .idle)
        XCTAssertEqual(SidebarActivity.classify(session, attention: "Approval needed"), .ready,
                       "Without a question on screen, a turn that asks is ready")
        XCTAssertEqual(session.projectPath, fixture.projects[0].path)
    }

    func testActiveSortsAQuestionFromAFailureAndKeepsACleanExitInHistory() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let model = fixture.model
        let asking = model.currentWorkspace.createConversation(for: .claude, title: "Asks a question")
        let failing = model.currentWorkspace.createConversation(for: .codex, title: "Exits with an error")
        let finishing = model.currentWorkspace.createConversation(for: .hermes, title: "Exits cleanly")
        model.openWorkspace(fixture.projects[1])
        let sessions = [asking, failing, finishing]
        for session in sessions { session.launch(.run, in: fixture.projects[0]) }
        try await waitUntil { sessions.allSatisfy { $0.terminal.activity.outputAge() != nil } }

        asking.terminal.send(txt: "menu\r")
        failing.terminal.send(txt: "fail\r")
        finishing.terminal.send(txt: "done\r")
        try await waitUntil { if case .exited(3) = failing.state { return true }; return false }
        try await waitUntil { if case .exited(0) = finishing.state { return true }; return false }
        // A real question arrives with the CLI's notification, which is what
        // has a background session read again.
        try await waitUntil { CLIPrompt.liveScreen(of: asking.terminal).contains { $0.contains("Trust this folder") } }
        asking.terminal.feed(text: "\u{1b}]777;notify;Claude Code;Permission needed\u{07}")
        func activity(_ session: TerminalSession) -> SidebarActivity {
            SidebarActivity.classify(session, attention: model.attentionMessage(for: session))
        }
        try await waitUntil { model.updateAttention(); return activity(asking) == .needsYou }
        XCTAssertEqual(activity(failing), .failed, "A failure out of view stays in Active")
        XCTAssertEqual(activity(finishing), .history, "A clean exit is not a failure")
        XCTAssertTrue(SidebarActivity.needsYou.asksForYou && SidebarActivity.failed.asksForYou
                      && SidebarActivity.ready.asksForYou && !SidebarActivity.idle.asksForYou)

        XCTAssertEqual(SidebarActivity.classify(failing, attention: nil), .history, "Seen, a failure joins History")
        // A mark clears only while the app is in front, as a person looking
        // would have it; a test runner in the background cannot look.
        if NSApp.isActive {
            model.selectLiveSession(failing)
            model.clearVisibleAttention()
            model.updateAttention()
            XCTAssertEqual(activity(failing), .history, "and is not raised again")
        }
        XCTAssertEqual(activity(asking), .needsYou, "A question on screen still needs you")
    }

    func testRowsHoldTheirPlacesWhileThePointerRestsOnTheSidebar() {
        let atlas = ProjectRecord(path: "/work/Atlas")
        let first = TerminalSession(agent: .claude, projectPath: atlas.path, title: "First")
        let second = TerminalSession(agent: .codex, projectPath: atlas.path, title: "Second")
        func snapshot(_ sessions: [TerminalSession], attention: [UUID: String] = [:]) -> SidebarSnapshot {
            SidebarSnapshot(projects: [atlas], sessions: sessions, profileID: "default", attention: attention)
        }
        let before = snapshot([first, second])
        let rested = SidebarOrder(before)
        let arrived = TerminalSession(agent: .hermes, projectPath: atlas.path, title: "Arrived")
        let later = snapshot([first, second, arrived], attention: [second.id: ""])

        XCTAssertEqual(later.conversations(in: .ready).map(\.id), [second.id], "Live, its turn moved it to Ready")
        XCTAssertTrue(later.conversations(in: .ready, holding: rested).isEmpty,
                      "Held, it stays where the pointer found it")
        XCTAssertEqual(later.conversations(in: .idle, holding: rested).map(\.id),
                       before.conversations(in: .idle).map(\.id) + [arrived.id],
                       "Held rows keep their order and a new row joins the end")
        XCTAssertEqual(later.conversations(in: .idle, holding: nil).map(\.id),
                       later.conversations(in: .idle).map(\.id), "Released, the live order returns")
    }

    func testRenderedRowDropsQueuedStatusWhenItsSessionStarts() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        fixture.defaults.set([
            ["project": fixture.projects[0].path, "agent": "claude", "conversation": UUID().uuidString,
             "title": "Review the layout", "selected": true] as [String: Any]
        ], forKey: "PrivateCLIHostRestorableSessions")
        let model = fixture.model
        model.restoreSessions()
        let session = model.currentSession
        session.markQueued()
        let view = NSHostingView(rootView: ProjectSidebar(model: model,
            onSelectSession: model.selectLiveSession, onStopSession: model.stopLiveSession,
            onRemoveSession: model.removeLiveSession))
        view.frame = NSRect(x: 0, y: 0, width: 300, height: 600)
        let window = NSWindow(contentRect: view.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: .aqua)
        window.contentView = view
        window.orderFront(nil)
        defer { window.orderOut(nil) }

        let queued = try await render(view, named: "sidebar-transition-queued")
        XCTAssertTrue(try visibleText(queued).contains("QUEUED"))
        session.launch(.run, in: fixture.projects[0])
        try await waitUntil { session.terminal.activity.outputAge() != nil }
        let running = try await render(view, named: "sidebar-transition-running")
        let text = try visibleText(running)
        XCTAssertTrue(text.contains("IDLE"), text)
        XCTAssertFalse(text.contains("QUEUED"), "The row must update along with its section heading: \(text)")
    }

    func testSidebarRendersAndNavigatesProjectsHistoryAndGlobalSearchInBothAppearances() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let model = fixture.model
        let active = model.currentWorkspace.createConversation(for: .claude, title: "Refine the project navigation")
        _ = model.currentWorkspace.restoreConversation(for: .codex, title: "Earlier decisions and keyboard shortcuts",
            conversationID: UUID().uuidString, selected: false)
        model.openWorkspace(fixture.projects[1])
        let queued = model.currentWorkspace.createConversation(for: .codex, title: "Review the conversation list")
        queued.markQueued()
        let attention = model.currentWorkspace.createConversation(for: .claude, title: "Approve the next step")
        attention.terminal.feed(text: "\u{1b}]777;notify;Claude Code;Approval needed\u{07}")
        try await Task.sleep(nanoseconds: 50_000_000)
        model.updateAttention()
        model.selectLiveSession(active)

        let view = NSHostingView(rootView: ProjectSidebar(model: model,
            onSelectSession: model.selectLiveSession, onStopSession: model.stopLiveSession,
            onRemoveSession: model.removeLiveSession))
        view.frame = NSRect(x: 0, y: 0, width: 300, height: 600)
        let window = NSWindow(contentRect: view.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = view
        window.orderFront(nil)
        defer { window.orderOut(nil) }

        for (appearance, suffix) in [(NSAppearance.Name.aqua, "light"), (.darkAqua, "dark")] {
            window.appearance = NSAppearance(named: appearance)
            model.sidebarNavigation.mode = .active
            try await render(view, named: "sidebar-active-\(suffix)")
            try click(view, x: 215, top: 88)
            try await render(view, named: "sidebar-projects-\(suffix)")
            XCTAssertEqual(model.sidebarNavigation.mode, .projects, "Projects tab must respond to a pointer click")
            model.sidebarNavigation.expandedHistory.insert(active.projectPath)
            try await render(view, named: "sidebar-history-\(suffix)")
            model.sidebarNavigation.expandedHistory.removeAll()
        }

        let search = try XCTUnwrap(descendants(view).compactMap { $0 as? NSTextField }.first)
        search.stringValue = "earlier decisions"
        search.delegate?.controlTextDidChange?(Notification(name: NSControl.textDidChangeNotification, object: search))
        try await render(view, named: "sidebar-search")
        XCTAssertEqual(search.stringValue, "earlier decisions")
        let fieldFrame = search.convert(search.bounds, to: view)
        XCTAssertGreaterThan(fieldFrame.width, 200)
        XCTAssertGreaterThanOrEqual(fieldFrame.minX, 0)
        XCTAssertLessThanOrEqual(fieldFrame.maxX, 300)
        // Clearing the query restores the project tree without changing projects.
        try click(view, x: 268, top: 133)
        try await render(view, named: "sidebar-search-cleared")
        XCTAssertEqual(search.stringValue, "")
        XCTAssertEqual(model.workingDirectory.path, active.projectPath)
    }

    func testSwitcherPutsUrgentWorkFirstTheScreenLastAndHistoryOnlyOnceTyped() {
        let atlas = ProjectRecord(path: "/work/Atlas")
        let beacon = ProjectRecord(path: "/work/Beacon")
        let shown = TerminalSession(agent: .claude, projectPath: atlas.path, title: "Design review")
        let waiting = TerminalSession(agent: .codex, projectPath: atlas.path, title: "Beacon release notes")
        let attention = TerminalSession(agent: .codex, projectPath: beacon.path, title: "Fix navigation")
        let queued = TerminalSession(agent: .hermes, projectPath: beacon.path, title: "Check copy")
        queued.markQueued()
        let earlier = TerminalSession(agent: .claude, projectPath: beacon.path, title: "Navigation decisions",
                                      pendingResumeID: UUID().uuidString)
        let otherProfile = TerminalSession(agent: .claude, projectPath: beacon.path, title: "Fix navigation too",
                                           profileID: "other")
        func list(_ query: String) -> [QuickSwitcherItem] {
            let snapshot = SidebarSnapshot(projects: [atlas, beacon],
                sessions: [shown, waiting, attention, queued, earlier, otherProfile], profileID: "default",
                attention: [attention.id: ""], query: query)
            return QuickSwitcherList.items(snapshot, query: query, onScreen: [shown.id], currentProject: atlas.path)
        }
        func names(_ query: String) -> [String] {
            list(query).map { item in
                switch item.target {
                case .conversation(let conversation): return conversation.session.displayTitle
                case .project(let project): return project.project.name
                case .command(let command): return command.rawValue
                }
            }
        }

        XCTAssertEqual(names(""), ["Fix navigation", "Check copy", "Beacon release notes", "Design review",
                                   "Beacon", "Atlas"], "Your turn first, what is on screen last, no history")
        XCTAssertEqual(names("navigation"), ["Fix navigation", "Navigation decisions"])
        XCTAssertEqual(list("navigation").map(\.section), [.conversations, .history])
        XCTAssertEqual(names("beacon"), ["Beacon release notes", "Fix navigation", "Check copy", "Beacon",
                                         "Navigation decisions"],
                       "A title match leads, and a project is listed for its own path only")
        XCTAssertTrue(names("unmatched").isEmpty)
    }

    func testChatsStartsAConversationWithoutAProjectInAFolderOfItsOwn() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let model = fixture.model
        let chats = try XCTUnwrap(model.projects.first)
        XCTAssertTrue(chats.isChats, "Chats comes first under Projects")
        XCTAssertEqual(chats.name, "Chats")
        XCTAssertTrue(chats.isAvailable, "Its folder exists before the first chat")
        XCTAssertFalse(model.canRemoveProject(chats), "Chats cannot be removed")
        XCTAssertFalse(fixture.projects.map(\.path).contains(chats.path))

        model.selected = .codex
        XCTAssertTrue(model.startNewChat())
        XCTAssertEqual(model.workingDirectory.path, chats.path)
        XCTAssertEqual(model.currentSession.projectPath, chats.path)
        XCTAssertEqual(model.currentSession.agent, .codex, "A chat starts with the selected provider")
        XCTAssertEqual(model.projects.filter(\.isChats).count, 1, "Starting a chat does not list Chats twice")

        let snapshot = SidebarSnapshot(projects: model.projects, sessions: model.allLiveSessions,
                                       profileID: model.selectedProfileID, attention: [:], query: "chat")
        let items = QuickSwitcherList.items(snapshot, query: "chat", onScreen: [], currentProject: chats.path)
        XCTAssertEqual(items.first?.id, "command:" + QuickCommand.newChat.rawValue)
        XCTAssertEqual(items.first { $0.id == "project:" + chats.path }?.shownDetail, "WITHOUT A PROJECT")
    }

    func testSwitcherRunsCommandsOnlyWhenAskedForByName() {
        let atlas = ProjectRecord(path: "/work/Atlas")
        let session = TerminalSession(agent: .claude, projectPath: atlas.path, title: "Shared chat notes")
        func list(_ query: String) -> [QuickSwitcherItem] {
            let snapshot = SidebarSnapshot(projects: [atlas], sessions: [session], profileID: "default",
                                           attention: [:], query: query)
            return QuickSwitcherList.items(snapshot, query: query, onScreen: [], currentProject: atlas.path)
        }
        XCTAssertFalse(list("").contains { $0.section == .commands }, "Nothing typed lists no commands")
        let shared = list("shared")
        XCTAssertEqual(shared.first?.section, .commands)
        XCTAssertEqual(shared.first?.id, "command:" + QuickCommand.sharedChat.rawValue, "The command asked for leads")
        XCTAssertTrue(shared.contains { $0.section == .conversations }, "A conversation that matches follows it")
        XCTAssertEqual(list("workflows").first?.shownDetail, "⌘⇧K", "A command names its shortcut")
        XCTAssertFalse(list("atlas").contains { $0.section == .commands })
    }

    func testSwitcherHighlightStaysWithItsRowWhenTheListResorts() {
        let atlas = ProjectRecord(path: "/work/Atlas")
        let sessions = [TerminalSession(agent: .claude, projectPath: atlas.path, title: "Design review"),
                        TerminalSession(agent: .codex, projectPath: atlas.path, title: "Release notes")]
        func items(attention: [UUID: String]) -> [QuickSwitcherItem] {
            let snapshot = SidebarSnapshot(projects: [atlas], sessions: sessions, profileID: "default",
                                           attention: attention)
            return QuickSwitcherList.items(snapshot, query: "", onScreen: [], currentProject: "/elsewhere")
        }
        let before = items(attention: [:])
        guard let chosen = QuickSwitcherSelection.moved(from: nil, by: 1, in: before),
              case .conversation(let row) = before[1].target else { return XCTFail("Two conversations listed") }
        XCTAssertEqual(chosen, before[1].id, "Down from the first row")

        let after = items(attention: [row.session.id: ""])
        XCTAssertEqual(after.first?.id, chosen, "Its turn moved it to the top while the switcher was open")
        XCTAssertEqual(QuickSwitcherSelection.index(of: chosen, in: after), 0, "The highlight went with it")
        XCTAssertEqual(QuickSwitcherSelection.index(of: nil, in: after), 0)
        XCTAssertEqual(QuickSwitcherSelection.index(of: "gone", in: after), 0, "A row that left hands back to the first")
        XCTAssertNil(QuickSwitcherSelection.index(of: chosen, in: []))
        XCTAssertEqual(QuickSwitcherSelection.moved(from: after.last?.id, by: 1, in: after), after.last?.id)
        XCTAssertEqual(QuickSwitcherSelection.moved(from: nil, by: -1, in: after), after.first?.id)
    }

    func testPointerTakesTheHighlightOnlyOnceItMoves() {
        var pointer = PointerIntent(at: CGPoint(x: 100, y: 100))
        XCTAssertFalse(pointer.follows(pointer: CGPoint(x: 100, y: 100)), "Rows that open beneath a still pointer")
        XCTAssertTrue(pointer.follows(pointer: CGPoint(x: 100, y: 112)))
        pointer.rowsChanged(pointer: CGPoint(x: 100, y: 112))
        XCTAssertFalse(pointer.follows(pointer: CGPoint(x: 100, y: 112)), "Rows that slide beneath it")
        XCTAssertTrue(pointer.follows(pointer: CGPoint(x: 101, y: 112)))
    }

    func testSwitcherShowsProjectPathsAsWrittenAndLabelsInCapitals() {
        let atlas = ProjectRecord(path: "/Work/Client Files/Atlas")
        let session = TerminalSession(agent: .codex, projectPath: atlas.path, title: "Review")
        let snapshot = SidebarSnapshot(projects: [atlas], sessions: [session], profileID: "default", attention: [:])
        let items = QuickSwitcherList.items(snapshot, query: "", onScreen: [], currentProject: "/elsewhere")
        XCTAssertEqual(items.first { $0.detailIsPath }?.shownDetail, "/Work/Client Files")
        XCTAssertEqual(items.first { !$0.detailIsPath }?.shownDetail, "ATLAS · CODEX · IDLE")
        XCTAssertEqual(items.first { !$0.detailIsPath }?.detail, "Atlas · Codex · Idle", "Spoken as written")
    }

    func testOnlyCommandKTogglesTheSwitcherAndNeverBehindASheet() async throws {
        var toggles = 0
        let shortcut = QuickSwitcherShortcut { toggles += 1 }
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300), styleMask: [.titled],
                              backing: .buffered, defer: false)
        window.orderFront(nil)
        defer { window.orderOut(nil) }
        XCTAssertNil(shortcut.handle(try key("k", .command, in: window)))
        XCTAssertNil(shortcut.handle(try key("K", [.command, .capsLock], in: window)),
                     "Caps Lock, which starts dictation, does not change ⌘K")
        // SwiftUI matched ⌘K to Workspace tools' ⌘⇧K; these all pass through.
        let others: [(String, NSEvent.ModifierFlags)] = [("K", [.command, .shift]), ("k", [.command, .option]),
                                                         ("k", [.command, .control]), ("k", []), ("j", .command)]
        for (characters, flags) in others {
            let event = try key(characters, flags, in: window)
            XCTAssertTrue(shortcut.handle(event) === event, "\(characters) \(flags)")
        }
        XCTAssertEqual(toggles, 2)

        let sheet = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 100), styleMask: [.titled],
                             backing: .buffered, defer: false)
        window.beginSheet(sheet, completionHandler: nil)
        defer { window.endSheet(sheet) }
        try await waitUntil { window.attachedSheet != nil }
        let behind = try key("k", .command, in: window)
        XCTAssertTrue(shortcut.handle(behind) === behind, "A sheet in front keeps its keys")
        XCTAssertEqual(toggles, 2)
    }

    func testCommandKOpensTheSwitcherAndReturnOpensTheMatchInItsProject() async throws {
        let fixture = try SidebarFixture()
        defer { fixture.cleanUp() }
        let model = fixture.model
        let first = model.currentWorkspace.createConversation(for: .claude, title: "Refine the project navigation")
        model.openWorkspace(fixture.projects[1])
        _ = model.currentWorkspace.restoreConversation(for: .codex, title: "Review the switcher",
            conversationID: UUID().uuidString, selected: false, updatedAt: Date(timeIntervalSince1970: 1_800_000_000))
        let older = model.currentWorkspace.restoreConversation(for: .claude, title: "Review the release notes",
            conversationID: UUID().uuidString, selected: false, updatedAt: Date(timeIntervalSince1970: 1_790_000_000))
        model.selectLiveSession(first)

        let view = NSHostingView(rootView: HostView(appDelegate: PrivateCLIAppDelegate(), model: model))
        view.frame = NSRect(x: 0, y: 0, width: 1200, height: 760)
        let window = NSWindow(contentRect: view.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = view
        window.orderFront(nil)
        defer { window.orderOut(nil) }
        // The window starts a conversation as it appears, which moves the
        // keyboard to its message field.
        try await waitUntil { model.currentSession.state.isRunning }
        try await render(view, named: "switcher-closed")
        XCTAssertNil(switcherField(in: view))
        let before = model.currentSession.id

        // Every press toggles it, while the once-a-second refresh runs.
        for _ in 0..<5 {
            _ = try await openSwitcher(model, window, in: view)
            try commandK(model, window)
            try await waitForSwitcherToClose(view)
        }

        // Escape closes it too, and neither opens anything.
        var field = try await openSwitcher(model, window, in: view)
        try await waitUntil { window.firstResponder === field.currentEditor() }
        try await render(view, named: "switcher-open")
        XCTAssertTrue(send(#selector(NSResponder.cancelOperation(_:)), to: field))
        try await waitForSwitcherToClose(view)
        XCTAssertEqual(model.currentSession.id, before)

        // The second match, an earlier conversation in the other project.
        field = try await openSwitcher(model, window, in: view)
        type("review", into: field)
        let search = try await render(view, named: "switcher-search")
        let text = try visibleText(search)
        XCTAssertTrue(text.contains("REVIEW THE SWITCHER") && text.contains("REVIEW THE RELEASE NOTES"), text)
        XCTAssertTrue(send(#selector(NSResponder.moveDown(_:)), to: field))
        XCTAssertTrue(send(#selector(NSResponder.insertNewline(_:)), to: field))
        try await waitForSwitcherToClose(view)
        XCTAssertEqual(model.currentSession.id, older.id)
        XCTAssertEqual(model.workingDirectory.path, fixture.projects[1].path)

        // Back across projects to active work.
        field = try await openSwitcher(model, window, in: view)
        type("refine", into: field)
        try await render(view, named: "switcher-refine")
        XCTAssertTrue(send(#selector(NSResponder.insertNewline(_:)), to: field))
        try await waitForSwitcherToClose(view)
        XCTAssertEqual(model.currentSession.id, first.id)
        XCTAssertEqual(model.workingDirectory.path, fixture.projects[0].path)

        for (appearance, suffix) in [(NSAppearance.Name.aqua, "light"), (.darkAqua, "dark")] {
            window.appearance = NSAppearance(named: appearance)
            _ = try await openSwitcher(model, window, in: view)
            let rendered = try await render(view, named: "switcher-\(suffix)")
            XCTAssertTrue(try visibleText(rendered).contains("REFINE THE PROJECT NAVIGATION"), suffix)
            try commandK(model, window)
            try await waitForSwitcherToClose(view)
        }
    }

    /// Presses ⌘K and waits for the field: SwiftUI can take more than one
    /// layout pass to add a new AppKit view.
    private func openSwitcher(_ model: HostModel, _ window: NSWindow, in view: NSView,
                              file: StaticString = #filePath, line: UInt = #line) async throws -> QuickSwitcherField {
        try commandK(model, window)
        let deadline = Date().addingTimeInterval(3)
        while switcherField(in: view) == nil, Date() < deadline {
            view.layoutSubtreeIfNeeded()
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        return try XCTUnwrap(switcherField(in: view), "⌘K did not open the switcher", file: file, line: line)
    }

    private func waitForSwitcherToClose(_ view: NSView) async throws {
        let deadline = Date().addingTimeInterval(3)
        while switcherField(in: view) != nil, Date() < deadline {
            view.layoutSubtreeIfNeeded()
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertNil(switcherField(in: view), "The switcher stayed open")
    }

    private func switcherField(in view: NSView) -> QuickSwitcherField? {
        descendants(view).compactMap { $0 as? QuickSwitcherField }.first
    }

    /// ⌘K as the app's key monitor receives it.
    private func commandK(_ model: HostModel, _ window: NSWindow) throws {
        XCTAssertNil(model.switcherShortcut.handle(try key("k", .command, in: window)), "⌘K must be taken")
    }

    private func key(_ characters: String, _ flags: NSEvent.ModifierFlags, in window: NSWindow) throws -> NSEvent {
        try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: flags,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
            characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: 40))
    }

    /// A key the field editor turns into a command, as Return or an arrow key.
    private func send(_ selector: Selector, to field: NSTextField) -> Bool {
        field.delegate?.control?(field, textView: NSTextView(), doCommandBy: selector) ?? false
    }

    private func type(_ text: String, into field: NSTextField) {
        field.stringValue = text
        field.delegate?.controlTextDidChange?(Notification(name: NSControl.textDidChangeNotification, object: field))
    }

    private func visibleText(_ bitmap: NSBitmapImageRep) throws -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLanguages = ["en-US"]
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: XCTUnwrap(bitmap.cgImage), options: [:]).perform([request])
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n").uppercased()
    }

    private func click(_ view: NSView, x: CGFloat, top: CGFloat) throws {
        let window = try XCTUnwrap(view.window)
        window.makeKey()
        let point = view.convert(NSPoint(x: x, y: view.isFlipped ? top : view.bounds.height - top), to: nil)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = try XCTUnwrap(NSEvent.mouseEvent(with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0))
            window.sendEvent(event)
        }
    }

    @discardableResult
    private func render(_ view: NSView, named name: String) async throws -> NSBitmapImageRep {
        // Let a regroup's move finish, so the render shows where rows settle.
        try await Task.sleep(nanoseconds: UInt64((HostTheme.Motion.move + 0.12) * 1_000_000_000))
        view.layoutSubtreeIfNeeded()
        let bitmap = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        if let output = ProcessInfo.processInfo.environment["M4IX_UI_PREVIEW_DIR"] {
            let directory = URL(fileURLWithPath: output)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(
                to: directory.appendingPathComponent(name + ".png"))
        }
        return bitmap
    }

    private func descendants(_ view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap(descendants)
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = Date().addingTimeInterval(3)
        while !condition(), Date() < deadline { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condition())
    }
}

@MainActor
private final class SidebarFixture {
    let root: URL
    let projects: [URL]
    let suite: String
    let defaults: UserDefaults
    let model: HostModel
    private let previousEnvironment = ProcessInfo.processInfo.environment
    private let overrideKeys = ["PRIVATE_CLI_HOST_CLAUDE_BIN", "PRIVATE_CLI_HOST_CODEX_BIN", "PRIVATE_CLI_HOST_HERMES_BIN"]

    init() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("sidebar-" + UUID().uuidString)
        projects = [root.appendingPathComponent("Atlas"), root.appendingPathComponent("Beacon")]
        for project in projects { try FileManager.default.createDirectory(at: project, withIntermediateDirectories: true) }
        suite = "m4ix.cli.sidebar." + UUID().uuidString
        defaults = UserDefaults(suiteName: suite)!
        defaults.set(projects[0].path, forKey: "PrivateCLIHostWorkingDirectory")
        defaults.set(projects.map(\.path), forKey: "PrivateCLIHostProjects")
        let executable = root.appendingPathComponent("fake-cli")
        try Data(#"""
        #!/bin/bash
        for argument in "$@"; do
            if [[ "$argument" == --version ]]; then
                [[ -n "$CLAUDE_CONFIG_DIR" ]] && printf '2.1.287 (Claude Code)\n' || printf 'codex-cli 0.159.3\n'
                exit 0
            fi
            if [[ "$argument" == status ]]; then printf 'Fixture account ready\n'; exit 0; fi
        done
        printf 'Sidebar fixture ready\n'
        IFS= read -r input
        if [[ "$input" == fail ]]; then exit 3; fi
        if [[ "$input" == menu ]]; then
            printf '\033[2J\033[HTrust this folder?\r\n❯ No, exit\r\n  Yes, trust it\r\nEnter to confirm · Esc to cancel'
            IFS= read -r input
        fi
        """#.utf8).write(to: executable)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: executable.path)
        for key in overrideKeys { setenv(key, executable.path, 1) }
        model = HostModel(defaults: defaults, profileBase: root.appendingPathComponent("data"))
    }

    func cleanUp() {
        model.prepareForTermination()
        model.stopAllSessions()
        for key in overrideKeys {
            if let value = previousEnvironment[key] { setenv(key, value, 1) }
            else { unsetenv(key) }
        }
        defaults.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: root)
    }
}
