import SwiftUI

/// What the menu bar and the ⌘K switcher can run. Each names its shortcut,
/// so the menus, the switcher and the tooltips agree.
enum QuickCommand: String, CaseIterable {
    case newConversation = "New conversation"
    case newChat = "New chat without a project"
    case sideBySide = "Claude and Codex side by side"
    case sharedChat = "Shared chat with Claude and Codex"
    case projectTools = "Project brief, tasks, and workspaces"
    case workspaceTools = "Changes, checks, and workflows"
    case terminal = "Show terminal controls"
    case logIn = "Log in or view login"
    case handOff = "Hand off to the other provider"

    var shortcut: String? {
        switch self {
        case .newConversation: return "⌘N"
        case .newChat: return "⌘⇧N"
        case .sideBySide: return "⌘\\"
        case .workspaceTools: return "⌘⇧K"
        case .terminal: return "⌘⇧T"
        case .sharedChat, .projectTools, .logIn, .handOff: return nil
        }
    }
}

/// The window's actions, registered by HostView when it appears, so the
/// menu bar can reach state that lives in the view.
@MainActor
final class HostCommands {
    static let shared = HostCommands()

    var perform: (QuickCommand) -> Void = { _ in }
    var toggleSidebar: () -> Void = {}
    var showChat: () -> Void = {}
    var toggleSwitcher: () -> Void = {}
    var selectProvider: (Agent) -> Void = { _ in }
}

/// The menu bar teaches the keys: every shortcut in the app is listed here,
/// and Help can search it. The window's own buttons take the keys first;
/// ⌘K reaches the switcher through its key monitor.
struct HostMenuCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Conversation") { HostCommands.shared.perform(.newConversation) }
                .keyboardShortcut("n", modifiers: .command)
            Button("New Chat Without a Project") { HostCommands.shared.perform(.newChat) }
                .keyboardShortcut("n", modifiers: [.command, .shift])
        }
        CommandGroup(before: .toolbar) {
            Button("Show or Hide Sidebar") { HostCommands.shared.toggleSidebar() }
                .keyboardShortcut("s", modifiers: [.command, .control])
            Button("Claude and Codex Side by Side") { HostCommands.shared.perform(.sideBySide) }
                .keyboardShortcut("\\", modifiers: .command)
            Divider()
            Button("Show Terminal Controls") { HostCommands.shared.perform(.terminal) }
                .keyboardShortcut("t", modifiers: [.command, .shift])
            Button("Show Chat") { HostCommands.shared.showChat() }
                .keyboardShortcut("l", modifiers: .command)
            Divider()
        }
        CommandMenu("Go") {
            Button("Jump to Conversation or Project…") { HostCommands.shared.toggleSwitcher() }
                .keyboardShortcut("k", modifiers: .command)
            Divider()
            ForEach(Array(Agent.allCases.enumerated()), id: \.element) { index, agent in
                Button(agent.title) { HostCommands.shared.selectProvider(agent) }
                    .keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: .command)
            }
        }
        CommandMenu("Session") {
            Button("Shared Chat with Claude and Codex…") { HostCommands.shared.perform(.sharedChat) }
            Button("Hand Off to the Other Provider…") { HostCommands.shared.perform(.handOff) }
            Divider()
            Button("Project Brief, Tasks, and Workspaces…") { HostCommands.shared.perform(.projectTools) }
            Button("Changes, Checks, and Workflows…") { HostCommands.shared.perform(.workspaceTools) }
                .keyboardShortcut("k", modifiers: [.command, .shift])
            Divider()
            Button("Log In or View Login…") { HostCommands.shared.perform(.logIn) }
        }
    }
}
