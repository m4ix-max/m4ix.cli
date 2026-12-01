import AppKit
import SwiftUI

struct SharedChatView: View {
    @ObservedObject var chat: SharedChat
    var profileID = "default"
    var recovery: ProductionCenter? = nil
    var onStart: ((HandoffDraft, String) async throws -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var handoffDraft: HandoffDraft?
    @State private var handoffStarted = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Shared chat").font(HostTheme.serif(.display))
                    Text("Claude, Codex and you · \(chat.project.lastPathComponent)")
                        .font(.callout).foregroundStyle(HostTheme.graphite)
                        .lineLimit(1).truncationMode(.middle)
                }
                Spacer()
                Menu {
                    Button("New discussion", action: chat.newDiscussion)
                    Divider()
                    ForEach(chat.history.threads) { thread in
                        Button(thread.title) { chat.select(thread.id) }
                    }
                } label: { Label("Discussions", systemImage: "clock") }
                .disabled(!chat.loaded || chat.isRunning)
                Button("Close") { chat.close(); dismiss() }.keyboardShortcut(.cancelAction)
            }.padding(24)
            Divider()

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if chat.thread.messages.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Give them something to think through together.")
                                    .font(HostTheme.serif(.display))
                                Text("Both agents read this discussion and take turns replying. Ask for competing approaches, a critique, or a plan for this project.")
                                Text("Use @claude or @codex to ask just one. Stop the exchange whenever you want to add your thoughts.")
                                Text("When the plan is ready, choose a provider under Send task to, review the task, then start an implementation conversation.")
                                    .font(.callout).foregroundStyle(HostTheme.graphite)
                            }.padding(.vertical, 24)
                        }
                        let days = ChatDay.starts(chat.thread.messages.map { $0.date })
                        ForEach(Array(chat.thread.messages.enumerated()), id: \.element.id) { index, message in
                            let opensDay = days.contains(index)
                            let continues = index > 0 && !opensDay && chat.thread.messages[index - 1].speaker == message.speaker
                            VStack(alignment: .leading, spacing: 16) {
                                if opensDay { ChatDay(date: message.date) }
                                ChatTurn(speaker: message.speaker, text: message.text, continues: continues, date: message.date)
                            }
                            .padding(.top, index == 0 ? 0 : (continues ? 12 : 24) as CGFloat).id(message.id)
                        }
                        if let speaker = chat.activeSpeaker {
                            ChatTurn(speaker: speaker, text: chat.partialReply,
                                status: "Replying · \(chat.repliesRemaining) repl\(chat.repliesRemaining == 1 ? "y" : "ies") remaining")
                                .padding(.top, chat.thread.messages.isEmpty ? 0 : 24)
                        } else if !chat.partialReply.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Unfinished reply · not shared").font(.caption).foregroundStyle(HostTheme.graphite)
                                ChatMessageBody(text: chat.partialReply)
                            }.padding(.top, 24)
                        }
                        Color.clear.frame(height: 1).id("latest")
                    }.padding(24).frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: chat.thread.messages.count) { _ in proxy.scrollTo("latest", anchor: .bottom) }
                .onChange(of: chat.thread.id) { _ in proxy.scrollTo("latest", anchor: .bottom) }
                .overlay(alignment: .bottomTrailing) {
                    if !chat.thread.messages.isEmpty {
                        Button { proxy.scrollTo("latest", anchor: .bottom) } label: {
                            Image(systemName: "arrow.down").padding(8)
                        }
                        .buttonStyle(.bordered).help("Jump to the latest reply").padding(12)
                    }
                }
            }
            Divider()
            VStack(alignment: .leading, spacing: 12) {
                if let failure = chat.failure {
                    Text(failure).font(.callout).foregroundStyle(.red).textSelection(.enabled)
                        .lineLimit(5)
                } else if !chat.notice.isEmpty {
                    Text(chat.notice).font(.callout).foregroundStyle(HostTheme.graphite)
                }
                HStack {
                    Toggle("Let them discuss", isOn: $chat.automatic).toggleStyle(.checkbox)
                        .disabled(chat.isRunning)
                    if chat.automatic {
                        Picker("Reply limit", selection: $chat.replyLimit) {
                            ForEach([2, 4, 6, 8, 12], id: \.self) { Text("\($0) replies").tag($0) }
                        }.labelsHidden().frame(width: 110).disabled(chat.isRunning)
                            .accessibilityLabel("Reply limit")
                            .help("Maximum replies before the discussion pauses")
                    }
                    Spacer()
                    if chat.isRunning {
                        Button("Stop", action: chat.stop).keyboardShortcut(".", modifiers: .command)
                            .buttonStyle(.bordered)
                    } else if !chat.thread.messages.isEmpty {
                        Button("Continue discussion", action: chat.continueDiscussion).disabled(!chat.canContinue)
                    }
                }
                TextEditor(text: $chat.draft)
                    .font(.system(size: 14)).frame(height: 76)
                    .padding(6).background(HostTheme.paperDeep)
                    .overlay(Rectangle().stroke(HostTheme.border, lineWidth: 1))
                    .accessibilityLabel("Message to the shared chat")
                    .disabled(!chat.loaded)
                HStack {
                    Picker("To", selection: $chat.recipient) {
                        Text("Both").tag("both")
                        Text("Claude").tag("claude")
                        Text("Codex").tag("codex")
                    }.frame(width: 150).disabled(chat.isRunning)
                    Text("⌘Return to send").font(.caption).foregroundStyle(HostTheme.graphite)
                    Spacer()
                    Menu("Send task to…") {
                        ForEach(Agent.allCases) { agent in
                            Button(agent.title) { handoffDraft = chat.handoff(to: agent, profileID: profileID) }
                        }
                    }
                    .disabled(!chat.canHandoff || onStart == nil)
                    .help("Review a task and discussion context before starting Claude or Codex")
                    // Inverted like the composer's Send, in either appearance.
                    Button { _ = chat.send() } label: {
                        Text("Send")
                            .font(HostTheme.prose(.caption, weight: .medium))
                            .foregroundStyle(HostTheme.onSignal)
                            .padding(.horizontal, 12)
                            .frame(height: 28)
                            .background(HostTheme.signal, in: RoundedRectangle(cornerRadius: HostTheme.controlRadius))
                    }
                    .buttonStyle(HoverButtonStyle())
                    .keyboardShortcut(.return, modifiers: .command)
                        .foregroundStyle(chat.canSend ? Color.black : HostTheme.graphite).disabled(!chat.canSend)
                }
            }.padding(24)
        }
        .frame(minWidth: 720, idealWidth: 840, minHeight: 620, idealHeight: 760)
        .background(HostTheme.paper).foregroundStyle(HostTheme.ink)
        .task { await chat.load() }
        .onDisappear { chat.close() }
        .sheet(item: $handoffDraft, onDismiss: {
            if handoffStarted { handoffStarted = false; chat.close(); dismiss() }
        }) { draft in
            HandoffView(draft: draft, recovery: recovery) { prompt in
                guard let onStart else { throw CommandError.failed("The implementation session is unavailable.") }
                try await onStart(draft, prompt)
                handoffStarted = true
            }
        }
    }
}
