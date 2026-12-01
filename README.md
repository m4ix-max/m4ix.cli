# m4ix.CLI

A small macOS app for Claude, Codex, and Hermes Agent. It shows conversations in a chat view while running each installed command-line tool in a real terminal, with projects and conversation history in the sidebar. The app does not contain any of the CLIs or any account credentials.

Open source under the MIT license. SwiftTerm retains its own MIT license;
both notices are included in packaged apps. Claude and Codex are installed
separately and remain subject to their providers' terms.

The interface uses m4ix's own palette, a cool ink on white sampled from the Erosion direction behind m4ix.com, with surfaces that follow the macOS appearance, a chat transcript and a dark terminal for native controls. The providers' marks are the only colour; what needs you is marked by a solid block of ink, pale in dark appearance. The sidebar sits a tone below the content, and Increase Contrast strengthens text and lines. Titles and names are set in Newsreader and labels in Chivo Mono. Both are bundled in `Resources/Fonts` under the SIL Open Font License, and their license texts ship in the app's `Licenses` folder.

## Build and open

Install the Claude and Codex CLIs separately, then check that `claude` and `codex` resolve in a terminal. Hermes Agent is optional: install it and check that `hermes` resolves to use the third provider. Build the app with:

```sh
bash Packaging/build-and-package.sh --install
```

The source lives in Dropbox. `.build` is a symlink to `~/Library/Caches/m4ix.cli/build`, so SwiftPM's cache of nearly a gigabyte never syncs. On a Mac where that link is missing, recreate it before building: `mkdir -p ~/Library/Caches/m4ix.cli/build && ln -s ~/Library/Caches/m4ix.cli/build .build`.

The script builds `PrivateCLIHost` in release mode and creates versioned app and ZIP artifacts in `outputs/`. It keeps the three newest versions there and removes older ones; set `M4IX_KEEP_BUILDS` to keep more. With `--install`, it installs the build as `~/Applications/m4ix.CLI.app` and retains the previous app under `~/Library/Caches/m4ix.cli/install-backups/`. The running app then shows **Restart to update** under the workspace bar, which quits and opens it again on the new build. A build without `--install` is offered the same way: on restart the app backs up its saved data, installs the build in place of itself, keeps the previous app under `updates/versions` in its data folder, and opens again. If an agent is still working, it asks first. Set `M4IX_INSTALL_DIR=/Applications` when building to choose the system Applications folder instead. The app was called Private CLIs before 0.5.0; the bundle ID and private profiles are unchanged, so logins and history carry over. The bundle is signed locally with an ad hoc signature; it is not notarized for distribution. It includes SwiftTerm's MIT license in `Contents/Resources/Licenses`.

## Use

Custom toolbar, sidebar, and workspace navigation controls highlight at once
on hover or press and fade over 150 ms when you move on. The menu bar lists
every shortcut: **File** for New Conversation (⌘N); **View** for the sidebar
(⌃⌘S), side by side (⌘\\), terminal controls (⌘⇧T) and chat (⌘L); **Go** for
the switcher (⌘K) and the providers (⌘1 to ⌘3); and **Session** for shared
chat, handoff, project and workspace tools (⌘⇧K), and login. Hover over controls for concise descriptions and keyboard
shortcuts where available.

Opening the app starts one blank conversation in your last-used project with
your last-used provider (Claude on first launch). Previous live conversations
remain under **Projects → History** as **Restored** and resume when selected.

1. Use **Add project** at the bottom of the sidebar to add a folder. The app also discovers projects from conversations in its private profiles. **Active** shows conversations across all projects in the selected account profile, grouped by what they ask of you: **Needs you**, **Failed**, **Ready**, **Working**, **Queued**, and **Idle**. While the pointer rests on the list, rows keep their places, so nothing moves under it; they regroup when it leaves. Every row names its project and provider. **Projects** shows expandable folders with active conversations and a separate, collapsible **History**. **Chats** comes first and is for talk that belongs to no project: it runs in an empty folder of its own, `~/Library/Application Support/m4ix.CLI Chats`, apart from your projects and the private profiles, and cannot be removed. **File → New Chat Without a Project** (⇧⌘N), the same item under **More session actions**, or ⌘K starts one with the selected provider. The first chat with each CLI asks once to trust that folder. Selecting a project sets the folder for new CLI sessions; selecting a conversation switches to its project and provider. The chosen sidebar view and expanded folders are remembered.
2. Select **Claude** or **Codex** in the toolbar. Open the toolbar menu and choose **Log in** to sign in with your private account. **New** (⌘N) opens a blank, separate session.
3. Type in the message composer below the chat. **Return** sends; **Shift Return** adds a new line. A message to Claude that starts with `!` runs as a shell command, as it does in Claude's own input, and the chat shows the command and its output. **⌘L** returns focus to the composer. Attachments and Send sit inside the same field, which grows with new lines. Replies render as selectable chat messages. Click website URLs or Markdown links to open them in Safari (the system browser is used if Safari is unavailable). File and email links use their usual apps; fenced code blocks have a Copy button. Login, menus, and approvals show the terminal when they need your response. Use the keyboard button beside the composer's image button, or **⌘⇧T**, for native terminal controls and shortcuts. When a CLI question or approval is open, **Answer in terminal** reveals its controls and places keyboard focus there; your message draft stays intact. **More session actions → Show terminal instead of chat** keeps the native terminal visible. While the terminal is in front the keyboard button stays highlighted; click it again, or press **⌘L**, to return to the conversation. The composer needs Claude 2.1.287 or Codex 0.159.3 or newer; an older CLI, or one that does not report its version, uses its own input instead.

   The bar sends only when the CLI's input line is on screen. When a menu holds the terminal, such as an approval, a folder-trust question, or Codex's update offer, Return there would choose an option, so the bar reads **Answer the terminal first** and waits. Answer the menu in the terminal itself. The check reads the live screen: Claude's input is the `❯` line between two rules, and Codex's is the last `›` line, which its menus number. Lines above Claude's input are the conversation and never count as a menu. Just before Return, the message's own line counts as the message even when it starts like an option, such as `1. Run the tests`.

   To dictate, press **Caps Lock** or click the microphone beside the image button, then speak. The words appear in the message field as they are recognized; press Caps Lock or click the microphone again to finish, then edit and send as usual. Nothing is sent until you press Return. Speech is transcribed on this Mac by macOS's on-device recognizers, which need macOS 26 or later, and the audio is not stored. English uses Apple's SpeechTranscriber model; languages it does not cover, such as Swedish, use the system dictation model, downloaded the first time that language is used. Right-click the microphone to choose among your Mac's preferred languages or to stop Caps Lock from starting dictation. Dictation finishes when the app moves to the background or you switch conversations. macOS asks for microphone access the first time; local builds are ad hoc signed, so it may ask again after each new build.

   To add images, drop them on the terminal or the editor, paste them with **⌘V**, or choose them with the image button beside **Send**. A copied image pastes into the editor even while the terminal has focus, and the cursor moves to the editor for the message; copied text still pastes where the cursor is. They wait above the text field as thumbnails; click a thumbnail's **×** to take it out. Each image is copied to `~/Library/Caches/com.maxblomqvist.privateclis/prompt-images` under a plain name, and copies older than 30 days are removed at launch. On send, the editor pastes each copy's path, waits until the CLI shows it as `[Image #n]`, then pastes the text and presses Return. A new conversation started with images opens without a prompt argument and receives the prompt the same way once its input line appears.
4. Select a conversation in **Active**, or expand a project and its **History** to return to earlier work. Within each group, conversations appear with the latest activity first and keep that order across restarts. Reading an older conversation keeps its place; sending a new message moves it to the top of its group. Live sessions for each project and provider remain active when you switch projects, providers, or conversations. Right-click a row and choose **Stop session** to end its CLI process or **Cancel queued session** to cancel a launch that has not started. Stopped rows move to History and can be removed with **Remove from history**.

   Press **⌘K** to jump without the sidebar: type part of a conversation's title, a project or a provider, move with ↑ and ↓, and press Return to open it in its own project and provider. Type a command's name, such as shared chat or workflows, to run it; matching commands come first, with their shortcuts. With nothing typed it lists active conversations, those waiting for you first and the one on screen last, then projects; earlier conversations join once you type. Escape, ⌘K or a click outside closes it.

   Chat reads the selected conversation from its provider profile and follows new replies while you are at the bottom. Every message, reply, and run of tool steps shows the time its provider logged it at the right edge of its first line. The first message of each day sits under a rule with the date, and hovering over a time shows the full date and second; Shared chat shows its times the same way. Sent images appear as thumbnails in Claude and Codex history, including image-only messages; the previews come from the saved conversation, so they survive removal of the temporary attachment copies. Codex's injected workspace instructions and environment context stay out of the chat. Scroll up to read earlier messages; **Jump to latest** returns to new output. Both providers and Shared chat support clickable links.

   Codex's queued questions bring the terminal into view. Click **Open questions** to open the answer form, or use the shortcut shown in the terminal. Follow the form's keys to choose or type an answer and submit it. Opening a form leaves the answer for you to choose. The chat and your unsent draft return when the form closes.

   In terminal mode, each live terminal retains up to 10,000 lines of scrollback. Its persistent scrollbar uses a high contrast paper thumb to show your current position. It supports dragging, clicking the track, wheel scrolling, and keyboard/accessibility navigation. **Jump to latest** returns to the live output. Approvals, option menus, and confirmation prompts come into view and receive keyboard focus when they appear or when you return to their session. When the normal CLI prompt returns, focus moves back to the message field with its draft intact. A small footer shows the active keyboard destination. Scrolling through earlier output reveals the full terminal viewport; the CLI input is concealed only when you return to the bottom.

   A row's group says whether its CLI is **Working** or **Idle**. Idle means terminal output is quiet and you have seen it; it does not certify that a task succeeded. A session you are not looking at moves to **Ready**, with a solid pixel, when its turn ends; to **Needs you** when its CLI shows a question or approval, which keeps it there until answered; and to **Failed** when it could not start or exited with an error, until you have seen it. A stop you asked for, or a clean exit, goes straight to History. Its project shows a solid count of conversations waiting for you, the provider carries a pixel, and the Dock icon counts the sessions waiting. When the app is in the background it also sends a macOS notification; click it to open that session. Looking at the session clears the mark. Claude's reminder a minute after a turn is skipped once you have seen the session. "Working" is read from the terminal: the CLIs redraw while they work and write nothing while idle. The explicit requests come from terminal notifications, which the launcher turns on for each session: Claude's `preferredNotifChannel` is passed with `--settings`, and Codex's `tui.notifications` with `-c`. Neither profile's files are changed. Hermes sends no terminal notifications, so the app reads its approvals and questions from the screen.
5. Live conversations are remembered every 30 seconds and on quit. On the next launch they return to their project's **History** marked **Restored**, while the new blank conversation appears in **Active**; each restored conversation resumes when you select it. Stopped sessions are not restored. Sidebar search finds project names and paths, conversation titles, and providers across all projects, including collapsed history. Clear the search to return to the previous view. Refresh remains at the bottom of the sidebar. Provider conversation files remain on disk; the sidebar no longer shows a separate Saved list.

The toolbar shows the project, conversation title, provider, a model menu, and a compact **Activity** control.

The model menu sets the model and reasoning effort for the selected provider's new and resumed conversations. Its label names what the next conversation will run; **Profile default** leaves the choice to the private profile's own settings. Claude offers its Fable, Opus, Sonnet, and Haiku aliases with low to max effort. Codex lists the models in its profile's model cache, each with the effort levels it supports. The choice is passed as launch flags for that session only: Claude's `/model` and `/effort` commands would save it as the profile's default, so the app does not use them, and neither profile's files are changed. A running conversation keeps the model it started with; the menu shows that model when it differs. Activity holds the account check and Codex background process count; **View terminals** opens Codex's native process manager.

The toolbar's Activity menu shows the CLI's account check. Its menu can repeat that check or open the current private profile in Finder. Right-click a project to show it in Finder or remove it from the sidebar. Removing a project from the sidebar leaves its folder and conversations intact. You can hide the sidebar from the toolbar when you want more terminal space.

For reliability checks, the toolbar menu also opens `host-events.jsonl` in Finder. This small local log records app and terminal lifecycle events, exit codes, and timeouts. Once a minute it adds a heartbeat with each running CLI's liveness, seconds since its last output and last keystroke, and the app's memory use. Any moment the interface stops responding for more than two seconds is logged as `main_thread_stall` with its length and the functions the interface was stuck in, sampled while it was stuck. Each time a session is marked for attention, `attention_raised` records whether a turn ended or the CLI asked. A message that could not be sent is logged as `prompt_delivery_interrupted` with where it stopped, whether a question or an unrecognised screen held the terminal, and the CLI's version. The log keeps about six days. It never records task text, conversation titles, credentials, or project paths. Keep it if a session fails so the failure can be traced later.

## Account separation

The app sets `CLAUDE_CONFIG_DIR` for Claude and `CODEX_HOME` for Codex. Their private profiles live at:

```text
~/Library/Application Support/Private CLI Host/claude
~/Library/Application Support/Private CLI Host/codex
```

The launcher clears inherited Claude, Anthropic, Codex, and OpenAI environment variables before starting any CLI. This prevents credentials or endpoints from another terminal or desktop app from silently changing the intended login. When available, the launcher links the canonical `~/.claude/CLAUDE.md` or `~/.codex/AGENTS.md` instruction file into the corresponding private profile. It does not link credentials or settings.

The sidebar reads conversation metadata from these private profiles. It does not copy transcripts into a second app database or mix in conversations from the ordinary Claude and Codex desktop profiles. The private profiles separate these CLI logins from the ordinary desktop apps. They are still in your macOS account and can access folders you grant them through normal filesystem permissions. This app provides one private profile per provider, not several accounts within one provider. Quitting the app gives hosted CLIs up to five seconds to stop, then force-stops any that remain; saved conversations remain available to resume on the next launch.

New conversation prompts are delivered through the terminal after its input becomes ready. The app records uncertain delivery and offers draft recovery rather than silently discarding an interrupted message.


## Hermes

Select **Hermes** in the toolbar to work with Hermes Agent in the selected
project. Unlike Claude and Codex, Hermes has no private profile here: it runs
from its own home, `HERMES_HOME` or `~/.hermes`, and follows the profile
`hermes profile use` made active, so its memory, skills, sessions, and
provider login are the ones its other surfaces use. The app itself only reads
that home: Hermes's session database names and orders conversations and
supplies the chat view. **Log in** opens `hermes model`, Hermes's provider
picker, and the account check reports `hermes auth status` for the
configured provider.

The launcher starts `hermes chat --cli`, the classic interface the message
field reads, whatever Hermes's default is. Hermes shows a bare `❯` only while
it waits for a message, so the message field sends only then. While Hermes
works, its input reads `⚕ ❯` and your message waits in the field. Approvals,
confirmations, and questions mark the input (`⚠ ❯`, `? ❯`) and number their
choices inside a panel; the terminal comes forward for them, and a session
you are not looking at is marked **Your turn**. Each new conversation's ID
is read from the banner Hermes opens with, so it can be restored after a
restart and resumed with `--resume`. The reasoning menu passes `--reasoning`
for one session; models stay with `hermes model`, because their names change
with the provider.

Side by side holds Claude and Codex. Choosing Hermes shows it alone and keeps
the layout for when Claude or Codex is chosen again. Shared chat is a
discussion between Claude and Codex, but **Send task to → Hermes** starts a
reviewed implementation conversation with Hermes.


## Claude and Codex together

**More session actions → Shared chat with Claude and Codex** opens
**Shared chat**, a conversation
with you, Claude, and Codex. Both agents receive the messages in the room and
take turns replying. **Let them discuss** defaults to six replies per exchange;
choose a different limit or turn it off for one reply from each. **Stop** (⌘.)
interrupts the current reply and stops the relay. An unfinished or failed reply
is never passed to the other agent.

Use **Send task to → Claude/Codex** when the discussion is ready for implementation.
Write the task and review or edit the completed discussion messages before
choosing **Start Claude/Codex**. The new conversation uses the discussion's
project and account profile. The room and its unsent draft remain available;
**Save for later** preserves the editable handoff in Recovery. Choosing a
provider only opens the review form and sends nothing.

Use **To → Claude/Codex**, or start a message with **@claude** or **@codex**, to
request just one reply. Send with **⌘Return**. After an exchange, add your own
message or choose **Continue discussion**. **Discussions** lets you start a new
room or reopen an earlier one. Closing the room stops its exchange; reopening
it restores the discussion and draft without starting the agents.

Shared chat starts its own Claude and Codex conversations using the selected
private account profile and toolbar model choices. It is intended for discussion
and project inspection: Claude has file-reading tools, and Codex runs with a
read-only filesystem sandbox and no interactive approvals. Take implementation
work to a normal terminal conversation. The shared transcript and delivery
positions are saved under `shared-chats/` in that account profile. Existing
terminal conversations are not imported into the room.

The relay reads structured CLI output and requires an explicit successful
completion before forwarding a reply. It does not infer completion from a
quiet terminal. The integrations follow the providers' documented
[Codex non-interactive mode](https://learn.chatgpt.com/docs/non-interactive-mode)
and [Claude programmatic mode](https://code.claude.com/docs/en/headless).

To work with both at once, click the split button beside the provider names or press **⌘\\**. Claude's selected conversation sits on the left and Codex's on the right, each with its own terminal, message field, draft, and dictation. The pane you are using carries a rule under its name, and the toolbar's model menu, activity, and **New** act on it; each pane header names its own status. Click inside the other pane, or its name in either place, to move there. A question or approval in the pane you are not using comes into view without taking the keyboard, and takes it when you move to that pane. Selecting a live conversation in the sidebar opens it in its provider's pane. The layout is remembered across launches; at the minimum window size, hide the sidebar for wider terminals.

Both providers use the selected project folder and keep separate live conversations. In a running conversation, open the session menu and choose **Hand off to Codex** or **Hand off to Claude**. Describe the next task and review the editable context before starting the other provider. The context begins with the current terminal screen only; add earlier decisions and relevant files yourself. The source conversation stays available.

For sequential work, let one agent finish an implementation and hand it to the other for review. For concurrent work, open **More session actions → Project brief, tasks, and workspaces…** and choose **Git workspaces**. Create one branch and workspace per agent. A new workspace starts at the current commit, leaving uncommitted changes in the source folder. The app adds the new folder to Projects. Briefs, tasks, and handoff history are shared across all worktrees of the repository. Review and integrate completed branches with Git in the terminal; the app never merges or deletes worktrees automatically.

Open **More session actions → Changes, checks, and workflows…**, or press **⌘⇧K**, for the production control center. It includes Git change review against session starting points, configurable Swift/launcher/release checks, workflows with explicit review and completion gates, recovered drafts and attachments, session queue controls, named account profiles, setup diagnostics, and staged updates with retained rollback copies. Handoffs include the shared brief, open tasks, current change summary, and recorded check results. Status changes and task completion remain explicit user decisions. Project records live in the private app data directory under `projects/`, with one record shared by the repository and its worktrees.


Prompt text and image drafts belong to individual live sessions. Delivery is serialized while images attach, and pending delivery is cancelled when the process stops. If delivery is interrupted, **Restore draft** recovers the text and images; check the terminal before sending again.

## Development checks

```sh
swift test --disable-sandbox
bash Tests/Launcher/agent-launcher-test.sh
swift build --disable-sandbox -c release
```

Test runs keep their data and event log in a temporary folder and never write into the private profiles. The opt-in live tests below use the private profiles' existing logins explicitly.

GitHub Actions runs the Swift and launcher checks, packages a signed app without installing it, and retains the ZIP as a build artifact. Requirements and the next work are in ROADMAP.md; what each release changed and how it was checked is in VERIFICATION.md.

To exercise a packaged build with your authenticated private accounts:

```sh
bash Packaging/build-and-package.sh
bash Tools/verify-packaged-app.sh
```

The verification opens a temporary app session, uses a separate UI preferences suite, and sends benign prompts. It checks a real Claude-to-Codex handoff, durable history, conversation resumption, image delivery, shutdown, and idle CPU/memory. Its report is saved under `outputs/packaged-runtime.*`. It leaves the installed app and its saved sidebar/session preferences intact. Both CLIs must already be authenticated and trust this source folder; the verifier never answers startup or approval menus.

`M4IX_SPEECH_TESTS=1 swift test --disable-sandbox --filter DictationTests` transcribes synthesized speech through the dictation recognizer with both on-device models. It needs macOS 26 and the English speech assets, and never opens the microphone.

`M4IX_REAL_CLI_TESTS=1 swift test --disable-sandbox --filter RealCLISmokeTests` also verifies live providers through the SwiftPM build. These tests are skipped in CI, which uses inert CLI fixtures for terminal lifecycle and prompt delivery checks.

`M4IX_HERMES_LIVE_TESTS=1 swift test --disable-sandbox --filter HermesTests/testInstalledHermesStartsAnswersAndRaisesItsApprovalInTheHost`
runs the installed Hermes through the launcher and a hosted terminal against a
local test model that asks to run a command, in a throwaway Hermes home. It
checks the banner's session ID, sending, the approval that must not be
answered, the denial, and the conversation in History and the chat view.

`M4IX_SHARED_CHAT_LIVE_TESTS=1 swift test --disable-sandbox --filter SharedChatTests/testAuthenticatedProvidersExchangeAndResumeReplies`
checks four real shared-chat replies, including resuming both providers. It
uses the private profiles' existing logins and requests no file changes or tools.

Release version and build number live in `Packaging/version.env`. Packaging without `--install` leaves the installed app alone until you choose Restart to update, so a build can be verified before installation.

## External distribution

The public release distributes MIT-licensed source. Build locally with the
command above; Apple Developer membership is not required. Local builds are
ad hoc signed. There is no Apple-notarized app download in this release.

Optional future notarized distribution:


Production packaging uses `bash Packaging/build-and-package.sh --production`
with a Developer ID Application identity and a notarization keychain profile.
It verifies Gatekeeper acceptance and produces a SHA-256 checksum alongside the
ZIP. See `Packaging/RELEASE.md` for the release procedure and required checks.
Ordinary local and CI packages use ad hoc signatures and are not notarized.
