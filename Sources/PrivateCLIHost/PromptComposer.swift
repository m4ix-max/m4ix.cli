import Foundation
import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The prompt bar under the terminal. It types into the CLI on screen, or
/// starts a conversation when none is running. Images come in by drop, by
/// paste, or from the image button. The host owns launch and PTY behavior
/// through `onSubmit`.
struct PromptComposer: View {
    enum Mode {
        /// Types into the running CLI's own prompt.
        case send
        /// A menu or dialog holds the CLI's screen, where Return would
        /// choose an option. Text can be drafted but not sent.
        case blocked
        /// The CLI is working and takes no message until its turn ends.
        /// Text can be drafted but not sent.
        case waiting
        /// No CLI is running here, so the text starts a new conversation.
        case start
    }

    let mode: Mode
    /// Side by side, only the pane in use answers Command-Return. Two Send
    /// buttons with one shortcut would send the first pane's draft.
    let takesKeyboardShortcut: Bool
    /// Moves the cursor into the bar each time it changes, as when an image
    /// is pasted while the terminal has focus.
    let focusRequest: Int
    let allowsAutomaticFocus: () -> Bool
    let agentName: String
    let projectName: String
    let isBusy: Bool
    let isEnabled: Bool
    /// Absent where the composer has no microphone, as in previews.
    let dictation: Dictation?
    /// The draft dictation writes into when started from this composer.
    let dictationTarget: String
    let isDictating: Bool
    let onDictate: () -> Void
    /// Called when the text field takes the keyboard, so a side-by-side
    /// pane can become the one in use.
    let onActivate: () -> Void
    let onSubmit: (String, [PromptImage]) -> Bool
    let onTerminal: () -> Void
    /// The terminal is in front of the chat, by choice or because it must be.
    let isShowingTerminal: Bool
    /// A login, a question or an older CLI keeps the terminal in front.
    let terminalIsRequired: Bool
    /// Codex has questions queued behind the one on screen.
    let hasQueuedQuestions: Bool
    let onShowChat: () -> Void

    @Binding private var taskText: String
    @Binding private var images: [PromptImage]

    init(
        text: Binding<String>,
        images: Binding<[PromptImage]>,
        focusRequest: Int = 0,
        allowsAutomaticFocus: @escaping () -> Bool = { true },
        mode: Mode,
        takesKeyboardShortcut: Bool = true,
        agentName: String,
        projectName: String,
        isBusy: Bool = false,
        isEnabled: Bool = true,
        dictation: Dictation? = nil,
        dictationTarget: String = "",
        isDictating: Bool = false,
        onDictate: @escaping () -> Void = {},
        onActivate: @escaping () -> Void = {},
        onTerminal: @escaping () -> Void = {},
        isShowingTerminal: Bool = false,
        terminalIsRequired: Bool = false,
        hasQueuedQuestions: Bool = false,
        onShowChat: @escaping () -> Void = {},
        onSubmit: @escaping (String, [PromptImage]) -> Bool
    ) {
        self._taskText = text
        self._images = images
        self.focusRequest = focusRequest
        self.allowsAutomaticFocus = allowsAutomaticFocus
        self.mode = mode
        self.takesKeyboardShortcut = takesKeyboardShortcut
        self.agentName = agentName
        self.projectName = projectName
        self.isBusy = isBusy
        self.isEnabled = isEnabled
        self.dictation = dictation
        self.dictationTarget = dictationTarget
        self.isDictating = isDictating
        self.onDictate = onDictate
        self.onActivate = onActivate
        self.onSubmit = onSubmit
        self.onTerminal = onTerminal
        self.isShowingTerminal = isShowingTerminal
        self.terminalIsRequired = terminalIsRequired
        self.hasQueuedQuestions = hasQueuedQuestions
        self.onShowChat = onShowChat
    }

    private var trimmedTask: String {
        taskText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmit: Bool {
        isEnabled && !isBusy && !isDictating && mode != .blocked && mode != .waiting && !(trimmedTask.isEmpty && images.isEmpty)
    }

    private var placeholder: String {
        if isDictating { return "Listening…" }
        return mode == .start ? "Start a conversation with \(agentName)…" : "Write to \(agentName)…"
    }

    private var buttonTitle: String {
        if isBusy { return mode == .start ? "Starting…" : "Sending…" }
        return mode == .start ? "Start" : "Send"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if mode == .blocked {
                HStack(spacing: 8) {
                    Image(systemName: "keyboard")
                    Text(hasQueuedQuestions ? "A question is waiting." : "A question or approval is waiting in the terminal.")
                    Spacer(minLength: 8)
                    Button(hasQueuedQuestions ? "Open questions" : "Answer in terminal", action: onTerminal)
                        .buttonStyle(HoverButtonStyle())
                        .foregroundStyle(HostTheme.ink)
                        .accessibilityIdentifier("promptAnswerTerminal")
                }
                .font(HostTheme.prose(.caption))
                .foregroundStyle(HostTheme.graphite)
            } else if mode == .waiting {
                HStack(spacing: 8) {
                    Image(systemName: "hourglass")
                    Text("\(agentName) is working. Send when its turn ends; your draft stays here.")
                    Spacer(minLength: 8)
                }
                .font(HostTheme.prose(.caption))
                .foregroundStyle(HostTheme.graphite)
            }

            VStack(alignment: .leading, spacing: 8) {
                if !images.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(images) { image in
                                PromptImageChip(image: image) { images.removeAll { $0 == image } }
                            }
                        }
                    }
                }
                ZStack(alignment: .topLeading) {
                    if taskText.isEmpty {
                        Text(placeholder)
                            .font(HostTheme.prose(.body))
                            .foregroundStyle(HostTheme.graphite)
                            .padding(.leading, 5)
                            .padding(.top, 4)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    // Read-only while dictating: each new phrase replaces the
                    // text after the draft that was there when listening began.
                    SubmittingTextView(
                        text: $taskText,
                        isEditable: isEnabled && !isBusy && !isDictating,
                        focusRequest: focusRequest,
                        allowsAutomaticFocus: allowsAutomaticFocus,
                        onSubmit: submit,
                        onImages: { images += $0 },
                        onActivate: onActivate
                    )
                    .frame(height: min(132, 44 + CGFloat(taskText.filter { $0 == "\n" }.count) * 18))
                    .accessibilityLabel("Prompt for \(agentName) in \(projectName)")
                    .accessibilityHint(accessibilityHint)
                    .accessibilityIdentifier("promptInput")
                }
                HStack(spacing: 12) {
                    Button(action: chooseImages) {
                        Image(systemName: "photo.badge.plus")
                            .font(HostTheme.icon(.toolbar))
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(HoverButtonStyle())
                    .disabled(!isEnabled || isBusy)
                    .help("Add images")
                    .accessibilityLabel("Add images")
                    .accessibilityIdentifier("promptAddImages")

                    Button(action: isShowingTerminal ? onShowChat : onTerminal) {
                        Image(systemName: "keyboard")
                            .font(HostTheme.icon(.toolbar))
                            .frame(width: 28, height: 28)
                            .background(isShowingTerminal ? HostTheme.paperDeep : Color.clear,
                                        in: RoundedRectangle(cornerRadius: HostTheme.controlRadius))
                    }
                    .buttonStyle(HoverButtonStyle())
                    .disabled(isShowingTerminal && terminalIsRequired)
                    .help(isShowingTerminal ? "Show chat (⌘L)" : "Terminal controls (⌘⇧T)")
                    .accessibilityLabel(isShowingTerminal ? "Show chat" : "Use terminal controls")
                    .accessibilityAddTraits(isShowingTerminal ? [.isSelected] : [])
                    .accessibilityIdentifier("promptTerminalControls")

                    if let dictation, Dictation.isSupported {
                        DictationControl(dictation: dictation, target: dictationTarget,
                                         isEnabled: isEnabled && !isBusy, onToggle: onDictate)
                    }
                    Spacer(minLength: 8)
                    if isDictating, let dictation {
                        DictationStatus(dictation: dictation, meter: dictation.meter)
                    } else {
                        // Side-by-side panes can be too narrow for the hint.
                        ViewThatFits(in: .horizontal) {
                            Text("↵ Send   ⇧↵ New line")
                                .font(HostTheme.prose(.caption))
                                .foregroundStyle(HostTheme.graphite)
                                .fixedSize()
                            Color.clear.frame(width: 0, height: 0)
                        }
                        .accessibilityHidden(true)
                    }
                    Button(action: submit) {
                        HStack(spacing: 6) {
                            Text(buttonTitle).font(HostTheme.prose(.caption, weight: .medium)).fixedSize()
                            Image(systemName: "arrow.up").font(HostTheme.icon(.inline, weight: .semibold))
                        }
                        .foregroundStyle(canSubmit ? HostTheme.onSignal : HostTheme.graphite)
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(canSubmit ? HostTheme.signal : HostTheme.paperDeep,
                                    in: RoundedRectangle(cornerRadius: HostTheme.controlRadius))
                    }
                    .buttonStyle(HoverButtonStyle())
                    .disabled(!canSubmit)
                    .keyboardShortcut(takesKeyboardShortcut ? KeyboardShortcut(.return, modifiers: .command) : nil)
                    .accessibilityLabel(mode == .start ? "Start a conversation" : "Send prompt")
                    .accessibilityIdentifier("promptSubmit")
                }
                .foregroundStyle(HostTheme.graphite)
            }
            .padding(12)
            .background(HostTheme.paperDeep.opacity(0.35), in: RoundedRectangle(cornerRadius: HostTheme.fieldRadius))
            .overlay {
                RoundedRectangle(cornerRadius: HostTheme.fieldRadius).strokeBorder(HostTheme.borderSubtle, lineWidth: 1)
            }
        }
        .frame(maxWidth: 1040)
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(HostTheme.paper)
    }

    private var accessibilityHint: String {
        switch mode {
        case .send: return "Sends to the conversation on screen. Press Return to submit, Shift Return for a new line"
        case .blocked: return "The terminal is showing a menu. Answer it in the terminal before sending"
        case .waiting: return "\(agentName) is working. Send when its turn ends"
        case .start: return "Starts a new conversation. Press Return to submit, Shift Return for a new line"
        }
    }

    private func submit() {
        guard canSubmit else { return }
        let task = trimmedTask
        if onSubmit(task, images) {
            taskText = ""
            images = []
        }
    }

    private func chooseImages() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.prompt = "Add"
        guard panel.runModal() == .OK else { return }
        images += panel.urls.compactMap { PromptImageStore.add(fileAt: $0) }
    }
}

/// One attached image, with a button to take it out again.
private struct PromptImageChip: View {
    let image: PromptImage
    let onRemove: () -> Void

    var body: some View {
        Image(nsImage: image.thumbnail)
            .resizable()
            .scaledToFill()
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: HostTheme.controlRadius))
            .overlay {
                RoundedRectangle(cornerRadius: HostTheme.controlRadius)
                    .strokeBorder(HostTheme.border, lineWidth: HostTheme.hairlineWidth)
            }
            .overlay(alignment: .topTrailing) {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(HostTheme.icon(.inline, weight: .bold))
                        .imageScale(.small)
                        .foregroundStyle(HostTheme.paper)
                        .frame(width: 16, height: 16)
                        .background(HostTheme.ink, in: Circle())
                }
                .buttonStyle(HoverButtonStyle())
                .padding(3)
                .accessibilityLabel("Remove image")
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Attached image")
    }
}

/// Takes images from ⌘V and drops as attachments, where a plain text view
/// would paste nothing or insert the file's path.
final class PromptTextView: NSTextView {
    var wantsPromptFocus = false
    var allowsAutomaticFocus: () -> Bool = { true }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if wantsPromptFocus { focusWhenAttached() }
    }
    func focusWhenAttached() {
        wantsPromptFocus = true
        DispatchQueue.main.async { [weak self] in
            guard let self, self.wantsPromptFocus, let window = self.window else { return }
            guard self.allowsAutomaticFocus() else {
                self.wantsPromptFocus = false
                return
            }
            if window.makeFirstResponder(self) { self.wantsPromptFocus = false }
        }
    }
    var onImages: (([PromptImage]) -> Void)?
    var onActivate: (() -> Void)?

    override func becomeFirstResponder() -> Bool {
        let became = super.becomeFirstResponder()
        if became { onActivate?() }
        return became
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if window?.firstResponder === self, event.type == .keyDown,
           event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
           event.charactersIgnoringModifiers?.lowercased() == "v", onImages != nil,
           PromptImageStore.canPasteImages(from: .general) {
            paste(nil)
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    override func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool {
        if item.action == #selector(paste(_:)), onImages != nil,
           PromptImageStore.canPasteImages(from: .general) { return true }
        return super.validateUserInterfaceItem(item)
    }

    override func paste(_ sender: Any?) {
        let images = PromptImageStore.images(from: .general, isPaste: true)
        guard images.isEmpty else { return onImages?(images) ?? () }
        super.paste(sender)
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let images = PromptImageStore.images(from: sender.draggingPasteboard, isPaste: false)
        guard images.isEmpty else {
            onImages?(images)
            return true
        }
        return super.performDragOperation(sender)
    }
}

/// A plain-text editor where Return submits and Shift or Option Return
/// inserts a line break. SwiftUI's TextEditor cannot intercept Return on
/// macOS 13, so this wraps NSTextView directly.
private struct SubmittingTextView: NSViewRepresentable {
    @Binding var text: String
    let isEditable: Bool
    let focusRequest: Int
    let allowsAutomaticFocus: () -> Bool
    let onSubmit: () -> Void
    let onImages: ([PromptImage]) -> Void
    let onActivate: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        let size = scrollView.contentSize
        let textView = PromptTextView(frame: NSRect(origin: .zero, size: size))
        textView.minSize = NSSize(width: 0, height: size.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.containerSize = NSSize(width: size.width, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true
        scrollView.documentView = textView
        textView.onImages = onImages
        textView.onActivate = onActivate
        textView.allowsAutomaticFocus = allowsAutomaticFocus
        textView.delegate = context.coordinator
        textView.drawsBackground = false
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.font = HostTheme.proseNS(.body)
        textView.textColor = HostTheme.inkNS
        textView.insertionPointColor = HostTheme.inkNS
        textView.textContainerInset = NSSize(width: 0, height: 4)
        textView.string = text
        if focusRequest > 0 { textView.focusWhenAttached() }
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? PromptTextView else { return }
        textView.onImages = onImages
        textView.onActivate = onActivate
        textView.allowsAutomaticFocus = allowsAutomaticFocus
        if focusRequest != context.coordinator.focusRequest {
            context.coordinator.focusRequest = focusRequest
            textView.focusWhenAttached()
        }
        if textView.string != text { textView.string = text }
        textView.isEditable = isEditable
        textView.isSelectable = isEditable
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: SubmittingTextView

        var focusRequest: Int

        init(_ parent: SubmittingTextView) {
            self.parent = parent
            self.focusRequest = parent.focusRequest
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }

        func textView(_ textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            guard selector == #selector(NSResponder.insertNewline(_:)) else { return false }
            // Keep IME composition (e.g. Japanese input) confirming on Return.
            if textView.hasMarkedText() { return false }
            let modifiers = NSApp.currentEvent?.modifierFlags ?? []
            if modifiers.contains(.shift) || modifiers.contains(.option) {
                textView.insertNewlineIgnoringFieldEditor(nil)
                return true
            }
            parent.onSubmit()
            return true
        }
    }
}
