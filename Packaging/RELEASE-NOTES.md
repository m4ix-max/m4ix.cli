# m4ix.CLI 0.21.0

Start a chat without a project. Chats comes first under Projects and runs
in an empty folder of its own, so a quick question no longer needs a
project folder, or your home folder, as its working place. File → New
Chat Without a Project (⇧⌘N), the same item under More, or ⌘K starts one
with the selected provider. Each CLI asks once to trust the new folder.

# m4ix.CLI 0.20.2

The More menu no longer stretches across a wide toolbar, which left its
arrow alone at the window's edge; the ellipsis is the whole control. Saved
drafts stop filling a band under the toolbar. A draft saved in the last
day, as after a crash or an interrupted send, still shows there; older
ones wait under More → Saved drafts.

# m4ix.CLI 0.20.1

Active now sorts conversations by what they ask of you. Needs you holds a
session with a question or approval on screen until you answer it.
Failed holds one that could not start or exited with an error until you
have seen it; before, it slipped into History unmarked. Ready is a turn
that ended while you were away, and Idle one you have seen. A stop you
asked for, or a clean exit, still goes straight to History.

While the pointer rests on the sidebar, rows keep their places, so nothing
moves under it. When the pointer leaves, they regroup in one short move.

The menu bar lists every shortcut, under File, View, Go and Session. ⌘1,
⌘2 and ⌘3 choose Claude, Codex and Hermes, and ⌃⌘S shows or hides the
sidebar. Tooltips name their shortcuts. In ⌘K, typing a command's name,
such as shared chat or workflows, runs it.

# m4ix.CLI 0.20.0

A calmer window. The toolbar keeps eight controls: the sidebar, the
project, the providers, side by side, the model, activity, New and More.
Shared chat, project tools and workspace tools moved into More, where
⌘⇧K still opens workspace tools. The sidebar's pencil is gone; New and ⌘N
start a conversation.

The band above each conversation that said Chat is gone. The keyboard
button beside the composer switches to the terminal and back, and stays
highlighted while the terminal is in front. When Codex has questions
queued, the composer's notice offers Open questions.

The sidebar sits a tone below the conversation. Each row takes two lines,
its title then its project and provider, and repeats its status only where
it differs from the heading above it.

The app now uses m4ix's own colours: a cool ink on white. What needs you
is marked by a solid block instead of lime, and the providers' marks are
the only colour. Increase Contrast in System Settings strengthens text and
lines.

Highlights appear at once and fade over 150 ms, and presses land at once.
Type, corner radii and icons each come from one small scale.

# m4ix.CLI 0.19.4

⌘K opens a switcher over the window. Type part of a conversation's title,
a project or a provider, move with the arrow keys, and press Return to open
it in its own project and provider. With nothing typed it lists active
conversations, those waiting for you first, then projects; earlier
conversations join once you type. Escape, ⌘K or a click outside closes it.

The highlight stays on the conversation you chose while the list updates
around it, and the pointer moves it only once you move the pointer.
Folder paths show as they are written.

# m4ix.CLI 0.19.3

Restart to update no longer hangs. It asked the app to quit from a place
where the quit could never finish, so the window stopped answering and the
build installed only after a force quit.

Messages that start with a number, such as "1. Run the tests", now send.
The message field read that line as a menu option and stopped short of
Return, leaving the text in the CLI's input. An earlier message like it,
still on screen, no longer holds up the next one, and a Claude shell
command no longer stops for a line in the conversation that only looks
like a question.

When a message cannot be sent, the event log records where it stopped,
what held the terminal and the CLI's version, never the text. The log now
keeps about six days instead of one.

# m4ix.CLI 0.19.2

Every message in chat now shows its time at the right edge of its first
line: your messages, each reply, and each run of tool steps. The first
message of each day sits under a rule with its date, and hovering over a
time shows the full date and second. Times come from the provider's own
conversation log, so earlier conversations show when each message was
written. Shared chat shows its times the same way.

# m4ix.CLI 0.19.1

The sidebar now opens with Active: conversations across all projects, grouped
by Your turn, Working, Queued, and Waiting. Every row names its project and
provider, and opening a conversation switches to the correct workspace.

Projects is an expandable list with active counts, attention badges, and
collapsed History for earlier conversations. Search covers projects, paths,
providers, and conversation titles, including hidden history. The selected
view and expanded folders are remembered. Add project and refresh stay at
the bottom, accessible without scrolling through conversations.

# m4ix.CLI 0.18.13

Sent images now appear as thumbnails in Claude and Codex chat history,
including messages containing only an image. Image tags and repeated
attachment labels are hidden. Codex's startup workspace instructions and
environment context no longer appear as a chat message.

# m4ix.CLI 0.18.12

Pasting an image whose clipboard also contains the literal `[image]` text
placeholder now attaches the actual image and shows its thumbnail in the
composer. Ordinary rich-text clipboard content still pastes as text.

# m4ix.CLI 0.18.11

Hermes's name and mark are violet in chat, with a deeper shade in light
appearance to keep the small label readable.

# m4ix.CLI 0.18.10

A message to Claude that starts with `!` runs as a shell command, as it does
in Claude's own input. The message field typed such commands and then
stopped short of Return, because Claude's input shows `!` in place of its
prompt sign while it takes one. The chat shows the command and its output
without Claude's log tags.

When a newer build is ready, a line under the workspace bar offers Restart
to update. It installs the build if that is still needed, quits, and opens
the app again; if an agent is working, it asks first. Builds from source
offer themselves to the running app, so installing one takes no command.

When the window stops responding for more than two seconds, the event log
records where the app was stuck as well as for how long.

# m4ix.CLI 0.18.9

The scrollbar's position mark is dark again in dark appearance. It had taken
the pale text colour and almost disappeared against the lime thumb. Building
from source keeps the three newest packages in `outputs/` and removes older
ones.

# m4ix.CLI 0.18.8

Choosing the terminal in place of chat is remembered when the app opens
again.

# m4ix.CLI 0.18.7

The chat shows the release in its lower right corner, as the terminal does,
so the version stays in view whichever of the two is showing.

# m4ix.CLI 0.18.6

Chat is calmer to read. Running text sits a step below full white, while bold
lead-ins and headings keep it and stand out, and the conversation column is
narrower, so a line holds about 100 characters. Claude's name and mark are
orange in chat, and Codex's are teal.

# m4ix.CLI 0.18.5

Chat text keeps its width. A message could be laid out a character or a word
to a line and run over the messages below it, after the chat measured it for
a size it then did not use. Measuring now happens apart from the text on
screen.

# m4ix.CLI 0.18.4

A conversation waiting for a free slot now says so in its chat, instead of
leaving a composer that cannot be clicked. When every slot is taken, the
conversation unused longest is paused to make room: it stops cleanly and
resumes where it left off when you open it. A conversation that is working,
waiting on a question or an approval, or running a command in the background
is never paused. When none can be paused, the waiting chat offers to allow
one more session.

# m4ix.CLI 0.18.3

The chat shows what the agent did between replies. Each run of tool calls
becomes one quiet line, such as "Read 3 files, edited 2 files and ran 9
commands", that opens to the list of steps. While the agent works, the line
under the conversation names its latest step instead of only saying it is
working. Claude, Codex and Hermes are each read from their own logs.

# m4ix.CLI 0.18.2

Replies in chat show their formatting. Lists hang from their bullets and
numbers, so a long item wraps clear of its marker, and numbered steps share
one column. Quotes carry a rule at the left, headings stand out, dividers
become rules, and tables are set in columns that wrap in a narrow pane.
Selecting text still runs across a reply's paragraphs and lists.

# m4ix.CLI 0.18.1

The chat view shows who wrote what. Your messages sit in blocks at the right,
and each reply runs under its provider's mark, shown once for a run of
messages from the same speaker. Shared chat uses the same layout, and message
text now lines up with its label.

# m4ix.CLI 0.18.0

Adds Hermes Agent as a third provider. Choose Hermes in the toolbar to run it
in the selected project, in a real terminal with the chat view, message
field, History, restoration, and Your turn marks. Hermes runs from its own
home and active profile, with its own memory, skills, and login; the app only
reads that home. The message field sends only at Hermes's bare prompt: while
Hermes works your message waits, and its approvals and questions bring the
terminal forward without being answered. Log in opens Hermes's provider
picker, and the reasoning menu applies to one session.

Side by side stays Claude and Codex; choosing Hermes shows it alone. Shared
chat's Send task to can start a reviewed Hermes conversation.

# m4ix.CLI 0.17.0

Shared chat can send an agreed task to Claude or Codex. Choose Send task to,
write the task, and review or edit the discussion context before starting a
new implementation conversation. The saved discussion and its unsent draft
stay available. Saved handoff drafts retain their discussion context.

Updates replace the app installation you are running. Successfully installed
packages are removed from staging, and restart clears completed or outdated
pending updates. Backups now include Shared chat and named profiles' project
records while keeping provider credentials separate.

Local installation defaults to ~/Applications/m4ix.CLI.app and retains the
previous app. M4IX_INSTALL_DIR selects another installation folder.

# m4ix.CLI 0.16.2

Orders sidebar conversations by their latest activity and preserves that order
across restarts. Reading an older conversation keeps its place; sending a new
message moves it to the top.

Codex's queued questions reveal the terminal with an Open questions button.
The answer form stays visible until submitted or cancelled, then returns to
chat with the unsent message draft intact.

# m4ix.CLI 0.16.1

Website URLs and Markdown web links in conversations and Shared chat open in
Safari by default. File and email links use their usual apps; website links
fall back to the system browser when Safari is unavailable.

# m4ix.CLI 0.16.0

Shows normal Claude and Codex conversations in a chat view with selectable
messages, clickable website and Markdown links, and copyable code blocks.
Shared chat uses the same link support. Existing provider transcripts supply
the messages without a second history database.

Terminal controls remain available with the keyboard button or Command Shift T.
Login and approval requests show the terminal automatically; the chat returns
when the request is answered.

# m4ix.CLI 0.15.2

Renames the sidebar's Live section to History and removes the separate Saved
conversation list. Session restoration and provider conversation files are
preserved.

# m4ix.CLI 0.15.0

Adds Shared chat: you, Claude, and Codex in one discussion, with each agent
receiving the other's completed replies. Open it from the speech-bubbles
button or More session actions. Let them take turns with a configurable reply
limit, address @claude or @codex for one reply, and stop at any point. Saved
discussions and drafts are separated by project and account profile.

This first version is for discussion and project inspection. It starts its
own provider conversations; existing terminal chats remain separate. Failed
and interrupted replies stop the relay. Closing a room stops the exchange;
reopening it does not automatically restart it.

# m4ix.CLI 0.14.0

Shows Claude and Codex side by side. Press ⌘\ or click the split button
beside the provider names, and each provider's selected conversation gets
its own terminal, message field, draft, and dictation. The pane in use
carries a rule under its name and drives the toolbar; a question in the
other pane comes into view without taking the keyboard. The layout is
remembered across launches.

# m4ix.CLI 0.13.0

Adds dictation to the message composer, as in Claude Desktop. Press Caps
Lock or click the microphone, speak, and the words appear in the message
field; press either again to finish. Nothing is sent until you press Return.
Speech is transcribed on this Mac by macOS's on-device recognizers, which
need macOS 26, and the audio is not stored. English uses SpeechTranscriber;
Swedish and other languages it does not cover use the system dictation
model, downloaded on first use. Right-click the microphone for the language
and the Caps Lock setting.

# m4ix.CLI 0.12.2

The message composer now stays on when Claude or Codex updates itself. It
previously required one exact version of each CLI, so the Codex 0.160.0 update
returned Codex sessions to the native terminal input. Any version from the
checked one onward now uses the composer; every send still reads the live
screen and waits when it does not recognise it.

# m4ix.CLI 0.12.1

Adds a consistent hover and press response for custom toolbar, sidebar, and
workspace navigation buttons. Tooltips now describe the eight workspace tool
tabs, provider switching, session activity, session rows, and key actions.

# m4ix.CLI 0.12.0

Adds a production workspace control center with named account profiles,
session queue and cancellation controls, Git change review against session
starting points, configurable project checks, gated multi-step workflows,
durable draft and image recovery, provider setup diagnostics, and staged app
updates with rollback copies. Handoffs now include project notes, open tasks,
change summaries, and recorded check results. New-session prompts are sent
through the terminal input so delivery can be tracked and recovered.

The app still opens one blank conversation in the last-used project with the
last-used provider. Earlier conversations remain available as **Restored**.

MIT-licensed macOS workspace for Claude and
Codex. It hosts locally installed CLIs in real terminals with separate private
profiles, persistent sessions, project briefs, reviewed handoffs, image
prompts, and isolated Git workspaces.

## Build and run

Requires macOS 13 or later and a Swift 6.2 or newer toolchain. Install and
authenticate Claude and Codex separately. Clone this repository, then run:

```sh
bash Packaging/build-and-package.sh --install
```

Local builds use ad hoc signing. This release distributes source through
GitHub's source archives; it does not include an Apple-notarized app download.
Apple Developer membership is not required to build from source.

Neither provider CLI, account credentials, licensed fonts, nor optional
animation tools are bundled. SwiftTerm's MIT notice and this project's MIT
notice are included in packaged builds. The current locally verified binary
targets Apple silicon; Intel runtime support has not been verified.

## Verification

On 2026-10-02, the full Swift suite ran 65 tests with one optional live-provider
test skipped and no failures. Launcher isolation checks and signed release
packaging passed.

Startup checks cover Claude and Codex, empty and restored session lists,
remembering the selected provider and project, repeated startup callbacks,
unavailable folders, and shutdown. The actual SwiftUI window is tested with
an inert CLI: one fresh chat starts while both restored chats remain idle.
Authenticated provider tests were not rerun for this update.

Optional Developer ID and notarization tooling remains available for future
distribution, but is not required for this source release.
