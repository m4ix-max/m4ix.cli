import AppKit
import SwiftUI

extension TerminalSession {
    /// Could not start, or exited with an error. A stop you asked for, or
    /// a clean exit, is not a failure.
    @MainActor var hasFailed: Bool {
        switch state {
        case .failed: return true
        case .exited(let code): return code.map { $0 != 0 } ?? false
        default: return false
        }
    }

    /// The terminal has to be in front: a login, a failed start, a CLI too
    /// old for the composer, or a question or approval waiting there.
    @MainActor var needsTerminal: Bool {
        if !compatibility.usesComposer || terminalResponseRequest != nil { return true }
        if case .running(.login) = state { return true }
        if case .failed = state { return true }
        return false
    }
}

struct SessionConversationView: View {
    @ObservedObject var session: TerminalSession
    @Binding var showTerminal: Bool
    let isActive: Bool
    let onActivate: () -> Void
    let onPromptFocus: () -> Void
    let onTerminal: () -> Void
    let onPasteImages: ([PromptImage]) -> Void
    /// Raises the concurrent session limit to the value given.
    var onAllowMoreSessions: (Int) -> Void = { _ in }
    @State private var transcript = ConversationTranscriptSnapshot()
    @State private var followsLatest = true

    private var conversationID: String? { session.activeConversationID ?? session.pendingResumeID }
    private static let release = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"

    var isShowingTerminal: Bool { showTerminal || session.needsTerminal }

    // No header band: the composer's keyboard button switches between chat
    // and terminal, and its banner names a waiting question.
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                // Keep the PTY mounted and sized while chat is visible, so
                // prompt delivery and terminal approval detection keep working.
                TerminalDeck(terminal: session.terminal, agent: session.agent,
                    hidesPrompt: !isShowingTerminal && session.compatibility.usesComposer,
                    takesAutomaticFocus: isActive && isShowingTerminal,
                    onActivate: onActivate, onPromptFocus: onPromptFocus, onPasteImages: onPasteImages)
                    .opacity(isShowingTerminal ? 1 : 0)
                    .allowsHitTesting(isShowingTerminal)
                    .accessibilityHidden(!isShowingTerminal)
                chat.opacity(isShowingTerminal ? 0 : 1)
                    .allowsHitTesting(!isShowingTerminal)
                    .accessibilityHidden(isShowingTerminal)
            }
        }
        .background(HostTheme.paper).foregroundStyle(HostTheme.ink)
        .onChange(of: isShowingTerminal) { shown in
            if !shown, isActive { onPromptFocus() }
        }
        .task(id: conversationID) {
            transcript = ConversationTranscriptSnapshot()
            followsLatest = true
            guard let conversationID else { return }
            let reader = ConversationTranscriptReader(agent: session.agent, profile: session.profileDirectory,
                                                       conversationID: conversationID)
            while !Task.isCancelled {
                let next = await reader.read()
                guard !Task.isCancelled else { return }
                if next != transcript { transcript = next }
                do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return }
            }
        }
    }

    /// The terminal shows its release in this corner. The chat covers the
    /// terminal, so it shows its own.
    private var releaseLabel: some View {
        Text("(release \(Self.release))")
            .font(HostTheme.prose(.caption))
            .foregroundStyle(Color(nsColor: NSColor(white: 0.42, alpha: 1)))
            .padding(.trailing, 24).padding(.bottom, 2)
            .allowsHitTesting(false)
    }

    private var chat: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    if transcript.messages.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            PixelMark(sprite: session.agent.mark, color: HostTheme.graphite)
                            Text(conversationID == nil ? "New conversation" : "Loading conversation…")
                                .font(HostTheme.serif(.display))
                            if session.slotWait == nil {
                                Text(conversationID == nil ? "Write below, or open Projects for earlier conversations."
                                    : "Your messages and replies will appear here.")
                                    .font(HostTheme.prose(.body)).foregroundStyle(HostTheme.graphite)
                            }
                            if conversationID != nil, !transcript.foundFile {
                                Button("View terminal output", action: onTerminal).buttonStyle(.borderless)
                            }
                        }.padding(.vertical, 24)
                    }
                    let days = ChatDay.starts(transcript.messages.map(\.date))
                    ForEach(Array(transcript.messages.enumerated()), id: \.element.id) { index, message in
                        let day = days.contains(index) ? message.date : nil
                        let continues = index > 0 && day == nil && transcript.messages[index - 1].speaker == message.speaker
                        VStack(alignment: .leading, spacing: 16) {
                            if let day { ChatDay(date: day) }
                            ChatTurn(speaker: message.speaker, text: message.text, continues: continues,
                                     steps: message.steps, images: message.images, date: message.date)
                        }
                        .padding(.top, index == 0 ? 0 : (continues ? 12 : 28) as CGFloat).id(message.id)
                    }
                    if let error = transcript.error {
                        Text(error).font(HostTheme.prose(.body)).foregroundStyle(HostTheme.graphite).padding(.top, 28)
                    }
                    if session.isWorking {
                        // The latest step says more than "working": Claude logs a
                        // step as it starts, Codex and Hermes once it is done.
                        let latest = transcript.messages.last?.steps.last
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text(latest?.title ?? "\(session.agent.title) is working…").lineLimit(1).truncationMode(.tail)
                                .font(HostTheme.prose(.caption)).foregroundStyle(HostTheme.graphite)
                        }.padding(.top, latest == nil ? 28 : 12)
                    }
                    if session.state == .queued, let wait = session.slotWait {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Image(systemName: "hourglass")
                                Text(wait.message).fixedSize(horizontal: false, vertical: true)
                            }
                            if let limit = wait.raisedLimit {
                                Button("Allow \(limit) sessions") { onAllowMoreSessions(limit) }
                                    .buttonStyle(.borderless)
                                    .foregroundStyle(HostTheme.ink)
                                    .accessibilityIdentifier("conversationAllowMoreSessions")
                            }
                        }
                        .font(HostTheme.prose(.caption)).foregroundStyle(HostTheme.graphite)
                        .padding(.top, transcript.messages.isEmpty ? 0 : 28)
                    }
                    Color.clear.frame(height: 1).id("latest")
                        .onAppear { followsLatest = true }
                        .onDisappear { followsLatest = false }
                }.padding(24).frame(maxWidth: HostTheme.readingWidth, alignment: .leading).frame(maxWidth: .infinity)
            }
            .onChange(of: transcript.messages.last) { _ in
                if followsLatest { proxy.scrollTo("latest", anchor: .bottom) }
            }
            .overlay(alignment: .bottomTrailing) {
                if !followsLatest, !transcript.messages.isEmpty {
                    Button("Jump to latest") { followsLatest = true; proxy.scrollTo("latest", anchor: .bottom) }
                        .padding(16)
                }
            }
            .overlay(alignment: .bottomTrailing) { releaseLabel }
        }.background(HostTheme.paper).foregroundStyle(HostTheme.ink)
    }
}
