# Release verification

What each release changed and the evidence it was checked against, newest
first. Notes for users are in `Packaging/RELEASE-NOTES.md`; requirements and
the next work are in `ROADMAP.md`.

## Chats without a project for 0.21.0

Every CLI runs in a working folder, so a chat without a project needs a
place of its own. Before, the way to ask a quick question was a project
at the home folder, which put the whole of it in the agent's working
folder. Chats is an empty folder, ~/Library/Application Support/m4ix.CLI
Chats, kept apart from the private profiles, which live in the app's own
data folder, so no relative path leads from one to the other. A test
process uses a temporary folder instead, as the profiles do. Chats is
listed first under Projects whether or not it has been used, cannot be
removed, shows as Chats instead of its folder name in the sidebar,
toolbar, switcher and Workspace tools, and has a speech mark instead of a
folder. Its folder is created with the project list, so it is available
before the first chat. New Chat Without a Project is in the File menu
with ⇧⌘N, in More, and in ⌘K. The CLIs' first visit asks to trust the
folder, which the app brings forward as it does any menu; it does not
change their settings to skip the question.

A new test starts a chat in the fixture model and checks the folder, the
place first in the list, the working folder, the provider, that Chats is
listed once and cannot be removed, and the switcher's command and detail.
The full suite ran 185 tests, with four opt-in skips and no failures, and
the launcher checks and the release build passed. The packaged 0.21.0
(69) was installed as ~/Applications/m4ix.CLI.app on 2026-12-01, with
0.20.2 kept under the install backups, and the running app was offered
Restart to update.

## The More menu and saved drafts for 0.20.2

Checking 0.20.1 in the installed app, from a screenshot, found two
faults the test renders had not shown. The More menu was the one toolbar
menu without a fixed size, so with four controls gone it stretched into
the free space and left its arrow alone at the window's right edge; the
renders were 960 and 1,200 points wide and the fault shows only wider.
It now has a fixed size and no arrow. A render of the window at 1,720
points, from a temporary test that was not kept, shows the toolbar ending
at the ellipsis.

A band counting saved drafts sat under the toolbar on every screen. The
fixtures have no drafts, so no render showed it. On a profile in daily use
it counted drafts weeks old, among them stray keystrokes and sends whose
delivery was never confirmed in conversations that went on. Nothing
expires a draft. The band now counts only drafts saved in the
last day, the case recovery exists for, and More lists all of them as
Saved drafts. No draft was deleted.

A new test covers which drafts ask for review. The full suite ran 184
tests, with four opt-in skips and no failures, and the launcher checks
and the release build passed. The packaged 0.20.2 (68) was installed as
~/Applications/m4ix.CLI.app on 2026-12-01, with 0.20.1 kept under the
install backups, and the running app was offered Restart to update.

## Active sorted by what it asks, the menu bar and ⌘K commands for 0.20.1

Linear's agent queue, read from the app on this Mac, keeps three ways a
session asks for you apart: needs your input, needs attention, and ready
for you. Active had one group for the first and third and none for
failure. It now has Needs you, Failed, Ready, Working, Queued and Idle.

Needs you comes from the screen, through the same reading that stops the
composer typing into a menu, so it holds until the question is answered,
seen or not. A background session used to be read only while it held a
queued prompt; it is now read once a second while it holds attention or
a question, a screen read for those sessions only. Failed comes from the
exit, Could not start or a non-zero code. It raises attention once, with a
notification when the app is in the background, and a session seen once
joins History for good. A stop you asked for, or a clean exit, never
counts. The plan had Idle folded under a count; it is a plain group,
because a fold would hide the conversation on screen whenever it is quiet.

While the pointer rests on the Active list, rows keep the places they had
when it arrived. A row whose state changes shows its new status where it
stands, a new row joins the end of its group, and a row that ended
leaves. When the pointer leaves, the list regroups in one 250 ms move, the
only animation besides hover. The move broke a render test in two runs:
the helper captured 120 ms after a change, mid-move, and read only the
wordmark. Renders now wait for the move to finish.

The menu bar held no commands. It now has File, View, Go and Session,
listing every shortcut, with ⌘1 to ⌘3 for the providers and ⌃⌘S for the
sidebar, which are new. The window's own buttons still take their keys
first and ⌘K still goes through its key monitor, so the menus are the
legend and a second way in. The window registers its actions with
HostCommands when it appears, because the menus cannot reach view state;
the app has one window. Tooltips give shortcuts in one form, "(⌘N)". ⌘K
runs a command named in the query, listed first with its shortcut, and
lists none when nothing is typed. The handoff form moved from an inline
closure into one method that the toolbar and the commands share.

New tests cover a question, a failure and a clean exit from fixture CLIs
out of view; the held order; and commands in the switcher. The path where
seeing a failure clears it runs only when the test runner is the active
app, because a mark clears only while the app is in front; the
classification of a seen failure is asserted either way. The menu items
themselves were not driven by tests. The full suite ran 183 tests, with
four opt-in skips and no failures, in each of the last two runs. In one
earlier run, testQueuedQuestionShortcutReachesThePTYWithoutSubmittingTheForm
found no question on screen just after the form opened; it builds its own
session and view, touches nothing this release changed, and passed four
runs of four in its suite. The launcher checks and the release build
passed. On 2026-12-01 the packaged 0.20.1 (67) was installed as
~/Applications/m4ix.CLI.app, replacing 0.19.4, which is kept under the
install backups, and the running app was offered Restart to update. The
installed app itself has not yet been checked by use.

## A calmer interface and m4ix's palette for 0.20.0

This release follows a study of Linear's design on 2026-12-01: a video with
three of its designers and engineers, eight of its own posts, and the
tokens and logic of the Linear desktop app 1.32.8 on this Mac, read from
its local cache. The method transfers; the look does not, so the faces,
pixel marks and layout stay.

Sizes, radii and timings are now roles in HostTheme, and a literal size no
longer compiles. Chrome went from 13 Newsreader sizes to 4, from 5 Chivo
Mono sizes to 2 with a 10 pt floor, from ten fixed system sizes shared by
text and icons to 2 text sizes and 2 icon sizes, and from six corner radii
to 4, 8 and 12. The chat's Markdown keeps its own content sizes, 13 pt for
code and tables, because the column tests are tuned to them; the sheets
keep the macOS text styles, which are a scale already. Hover and press
follow Linear's contract: a highlight lands at once and fades over 150 ms,
and a press lands at once, without the old shrink.

The toolbar went from twelve targets to eight. Shared chat, project tools
and workspace tools were each also in More, and now live only there;
⌘⇧K moved with workspace tools onto its menu item. The sidebar's pencil
duplicated New. The band above each conversation repeated the composer:
its terminal toggle is now the composer's keyboard button, highlighted
while the terminal is in front, and its Open questions button is the
composer's notice, whose button already opened queued questions through
the same path. Side by side, about 137 points of chrome stood above the
first message and about 92 do now, measured from the renders. The pane
header names each pane's status, so the toolbar's activity shows only its
dot there.

That dot had never drawn. A SwiftUI menu label renders text and symbols,
not shapes, and the before renders show no dot in either layout; the lime
"working" meaning existed only in code. It is a symbol now.

Lime carried eight visible meanings: your turn, with its pixel and count;
start; send; recording; the terminal cursor; the scrollbar thumb; a
selected tab; and a notice tint. The palette it belonged to, with ink #141414,
paper #EBEAEA and violet #A082F0, was not the app's own. It is replaced by
m4ix's own palette, sampled
from the Erosion direction behind m4ix.com: white, ink #101012, graphite
#55565A, ash #93949A, and quiet lines of ink at a tenth. What needs you is
now a solid block of ink, pale in dark appearance. Send keeps the same
inversion; recording is an inverted ink chip; the cursor and scrollbar
thumb are the terminal's paper; Hermes's dark mark moved from #A082F0 to
#9E84E6. The app icon is redrawn in the same ink and white.

Increase Contrast now strengthens graphite, reply text and both lines. A
probe found that NSAppearance(named:) returns plain Aqua for the
high-contrast names, so a test cannot build that appearance. Each role is
therefore a table of four values with a pure resolver, which the tests
check directly, and the live colour treats Increase Contrast as on when
either the system's high-contrast appearance or NSWorkspace's
accessibilityDisplayShouldIncreaseContrast says so. Whether the window
redraws at once when the setting changes was not observed; the setting
was not toggled on this Mac.

The sidebar sits one tone below the content, as Linear's sits one
elevation down. Rows take two lines and repeat their status only where it
differs from the heading, as Stopping does from Working; the "Across all
projects" caption, the folder icons and the selected row's ink bar are
gone. The rendered-row test still reads Queued and then Waiting, now from
the heading. The switcher is a raised panel with the overlay radius.

New tests cover the timing and the contrast tables; the font test moved to
the roles, the sidebar test's clicks to the shorter header, and the
scrollbar test from a lime thumb to a paper one. The full suite ran 180
tests, with four opt-in skips and no failures, in each of the last two
runs. One earlier
run failed testChatShowsApprovalAndReturnsToDraftAfterAnswer after 5.9 s
waiting for window focus while other test windows opened; the test passed
alone, three times in its own suite and in every later full run, and its
logic does not touch what changed. The launcher checks passed. Light and
dark renders of the sidebar, switcher, workspace and side by side were
compared before and after. Version 0.20.0 (66) was not packaged or
installed.

## The ⌘K switcher for 0.19.4

⌘K opens a switcher over the window. It searches as the sidebar does,
through the same snapshot, and opens a row through the same selection the
sidebar uses, so a conversation opens in its own project and provider. It
lists active conversations by urgency and then recency, with the one on
screen last, then projects, and once something is typed, earlier
conversations. A match in a title leads, and a project is listed for its
own path, not for a conversation inside it. The field is an NSTextField
whose delegate turns the arrow keys, Return and Escape into list commands,
because SwiftUI's key handlers need macOS 14.

The first version bound ⌘K with a hidden SwiftUI button, as ⌘L is bound.
Its window test opened the switcher in some runs and never in others. In
every failing run the press had opened Workspace tools, whose shortcut is
⌘⇧K: SwiftUI matched the plain ⌘K to it, and which of the two won changed
from one test process to the next, five runs in eight. The real app would
have done the same in some launches. ⌘K now goes through a local key
monitor, as Caps Lock does for dictation. It takes exactly ⌘K, with or
without Caps Lock, and only when no sheet or modal panel is in front, and
leaves ⌘⇧K alone. The tests drive the monitor's handler; delivering key
events to a local monitor is AppKit's part, which dictation already relies
on.

On 2026-11-20 the full suite ran 175 tests, with four opt-in skips and no
failures, and the launcher checks passed. New tests cover the list order,
search, sections and other profiles; the keys the monitor takes and passes,
including Caps Lock and a sheet in front; and the hosted window, where ⌘K
opens and closes the switcher five times running, Escape closes it with
nothing opened, and Return opens an earlier conversation in the other
project after ↓, then active work back in the first. That window test
passed eight runs of eight once ⌘K moved to the monitor. Light and dark
previews were rendered and inspected. Version 0.19.4 (65) was not packaged
or installed.

Three fixes followed a study of Linear's label picker on 2026-12-01. The
highlight was a position in a list that re-sorts while it is open, so a
session whose turn ended moved up and the highlight stayed behind on
whatever took its place. It now belongs to the row, and falls back to the
first row only when its row leaves the list. Rows that open or slide
beneath a resting pointer no longer take the highlight: the pointer takes
it once it has moved since the rows last changed. Whether SwiftUI reports
hover for a row that slides under a still pointer was not observed
directly; the guard holds either way. Project paths were set in capitals,
which misstated them. They now show as written, in Newsreader, cut from
the front as the sidebar cuts them. New tests cover the highlight across a
re-sort, the pointer rule and the paths. The full suite ran 178 tests,
with four opt-in skips and no failures, and the launcher checks passed.

## Restart to update, numbered messages and shell commands for 0.19.3

Restart to update hung on every release since 0.18.10. The button runs
`restartToUpdate()` in a Task, and a main-actor Task runs as a block on the
main queue. From there `NSApp.terminate` met `.terminateLater` and waited
for the reply in a nested run loop, and CFRunLoop does not serve the main
queue inside one of its own blocks; the reply comes from a main-actor Task,
so it never came. ⌘Q arrives as an event, outside any block, which is why an
ordinary quit worked. A 40-line AppKit program reproduced it: terminate
asked from a timer quit, from a main-actor Task it hung for the full five
seconds allowed, and performed on the next pass of the run loop it quit.
`terminateApp` now performs `terminate:` with no delay. The restart tests
replace `terminateApp`, so they never reached this path. A new test uses a
probe that waits for a main-queue reply as the delegate does: asked inside
a main-queue block the reply never arrives, and through the new request it
does.

The event log of 18 to 20 November held one interrupted send, a `!` command
to Claude, and Recovery held seven unconfirmed drafts back to October, two
of them `!` commands. Claude Code 2.1.329, run through the launcher under a
pseudo-terminal and never sent Return, draws shell mode as 2.1.296 did, now
with a blank line above the footer. The fault was the composer's. In shell
mode the menu check looked for the input box without the shell flag,
missed it, and read the whole conversation above for options, and the
indented footer, `! for shell mode`, passed for an input line. Apart from
shell mode, the guard against numbered options covered the whole screen: a
message starting `1.` stopped before Return, and once on screen as an
earlier prompt it refused every later send. Rows above Claude's box are now
conversation and rows below it still block. The check before Return is
given the text just typed, and its own line is not an option when it shows
that text exactly, or its first 20 characters or more once wrapped, so a
short option such as `❯ 1. Yes` never passes for longer text. Interrupted
sends now record the stage, whether a question or no recognised input held
the screen, and the CLI version.

Two freezes in the same days, of 7 and 4 seconds, were sampled in the
one-second attention timer, stopped on a lock word and a Unicode table
lookup. That timer's screen reading measured 0.29 ms per Claude session and
0.16 ms per Codex session in a release build, with the patterns already
cached, so it was left alone. The Mac had 39 of its 40 GB of swap in use
during this check, which fits a thread waiting on cold pages. The log
rotated at 1 MB, about 18 hours of ten sessions' heartbeats, so a freeze
from the day before was gone; it now rotates at 4 MB.

On 2026-11-20 the full suite ran 172 tests, with four opt-in skips and no
failures, under the Swift 6.4.2 toolchain; the run left the real event log
untouched. Launcher checks passed. New tests cover the quit request, sends
under conversations that read like menus in both modes, numbered and
wrapped messages, a short option against longer text, and Codex's composer
and update offer. Version 0.19.3 (64) was not packaged or installed. The
running 0.19.2 still hangs on Restart to update, so this build goes in with
`build-and-package.sh --install`, then ⌘Q and opening the app again.

The first CI run of these commits, on 2026-11-20, failed three tests that
had only ever run on this Mac. The 0.18.13 picture test sampled every 8
pixels, which on CI's 1x display is a quarter of the samples a Retina Mac
takes, and counted 430 against a floor of 500; it now samples every 8
points and asks for more than 350, where three pictures give about 430 and
two about 290. The 0.19.2 time test looked for `10:30 PM` as OCR reads it,
but a 12-hour clock formats it with a narrow no-break space before PM; the
match now leaves spaces out, and it passes with the US clock and UTC that
reproduced the failure here. The concurrent-output gate measured 92 and
94 ms on CI in October and 119 ms that day against 100 ms; CI now gets 250.

## Message times for 0.19.2

Every message in the chat view and in Shared chat shows its time at the
right edge of its first line: yours above its block, a reply on its header
or on a line of its own just above it, and a run of tool steps on its
summary line. The first message of each day sits under a rule with its
date, so the times stay short; hovering shows the full date and second.
Times come from the providers' own logs: the `timestamp` on each Claude and
Codex JSONL line, and the `timestamp` column of Hermes's messages table.
Shared chat already saved a date with each message. A run of steps carries
its first step's time, and a line without a stamp shows no time rather than
an invented one. Stamps are read with `Date.ISO8601FormatStyle`, which
parsed 50,000 of them in 36 ms on this Mac; a reused
`ISO8601DateFormatter` took 1.7 s for the same set.

On 2026-10-29 the full suite ran 169 tests, with four opt-in skips and one
failure. `TerminalPerformanceTests.testConcurrentTerminalOutputKeepsMainActorResponsive`
measured a 182 ms stall against its 100 ms limit while the load average
was about 23; it passed three of three runs alone and touches no chat code.
Launcher checks passed. New tests cover Claude and Codex stamps, including
one without milliseconds and an unstamped line, Hermes times, day lines
across midnight in Stockholm against UTC, and rendered times, which OCR
finds at the right edge of the column at 800 and 440 points in both
appearances. Previews are in `outputs/chat-times-0.19.2`. All 149 user and
assistant lines in a live Claude log carried a stamp.

Version 0.19.2 (63) was packaged from the working tree; the app signature
and archive checksum verify. The running 0.18.13 still held 0.19.1 staged
from 2026-10-23, and any quit installs whatever is staged, so 0.19.2
replaced that staged copy and verifies in place. Restart to update still
hangs, so the build installs on an ordinary quit. The installed app was not
changed and the running app was not restarted.

## Sidebar navigation for 0.19.1

Active groups conversations from every project in the current account
profile by attention and running state. Projects uses an expandable list,
with active work above collapsed history. Search includes project paths,
provider names, and earlier conversations. Folders with the same name show
their parent path. Selecting a conversation routes to its own workspace and
provider without changing its activity timestamp. Sidebar activity changes
are observed separately from selection, avoiding session-resume effects.

On 2026-10-23 the full Swift suite ran 166 tests, with four opt-in skips and
no failures. Launcher checks passed. Eight new tests cover grouping and
profile isolation, global search and duplicate folder names, cross-project
selection, saved navigation, background state changes, work-to-waiting
transitions, and rendered sidebar controls. Native pointer events verify
the Projects tab and clearing search. An OCR check of the rendered sidebar
verifies that Queued disappears from the row when its session starts;
the row observes the session directly as well as the grouped list.
Light and dark previews, expanded history, search results, and the minimum
960 × 600 workspace were rendered
and inspected in `outputs/sidebar-redesign`. Authenticated provider smoke
tests were not rerun for this navigation change.

Version 0.19.1 (62) was packaged from the working tree. The local app
signature and archive checksum verify, and the build is offered to the
running app through Restart to update. The current app was not restarted.

## Sent image thumbnails and startup context for 0.18.13

Version 0.18.12 fixed clipboard image detection in the composer, but chat
history still reduced every image to a text placeholder. The transcript
reader now derives bounded previews from Codex's embedded image data and
Claude's base64 image blocks. It downsamples off the main thread and keeps
only the preview in memory. Image-only messages remain visible, and a
missing or invalid picture shows Image unavailable. No remote image URL
is fetched and no second transcript store is created.

The current Codex log wraps pictures in separate image tags and repeats
their labels at the start of the prompt. Those tags and leading labels are
removed when attached image blocks are present; ordinary mentions remain.
The same log starts its workspace instructions with `# AGENTS.md instructions`,
while the old filter required a following `for /path`. Both headings are
now hidden along with environment context.

On 2026-10-20 the full suite ran 158 tests, with four opt-in skips and no
failures. Launcher checks passed. Regression coverage includes current and
older startup records, both providers' embedded pictures, image-only and
multiple-image turns, malformed image data, literal tags in ordinary text,
incremental reads, and the clipboard placeholder fix. Chat previews at 800
and 440 points were rendered and inspected in
`outputs/chat-images-0.18.13/chat-images-{800,440}.png`; pixel assertions
also check that the pictures are drawn.

Version 0.18.13 (60) was packaged from the working tree and installed to
~/Applications. The app signature and archive checksum verify, and the
installed executable matches the package. The previous 0.18.12 app is kept
in install-backups. The running app is offered Restart to update.

## Hermes chat colour for 0.18.11

Hermes's name and mark now use violet through the same provider tint as
Claude and Codex. Dark appearance uses the existing accent, #A082F0; light
appearance uses #7149B8. Against their chat backgrounds the contrast ratios
are 6.09:1 and 5.23:1 respectively.

The existing chat preview includes Hermes beside Claude and Codex. Both
appearances were rendered and inspected in
`outputs/hermes-colour-0.18.11/chat-colours-{dark,light}.png`. On 2026-10-14
the full suite ran 154 tests with four opt-in tests skipped and no failures,
and the launcher checks passed.

Version 0.18.11 (58) was packaged and installed to ~/Applications. Its
signature and archive checksum verify, and the installed executable matches
the package. That package was built before the change was committed, so its
stamp names 0bc1a16 with uncommitted changes. No source file changed between
the build and the commit on 2026-10-16. Version 0.18.10 is retained in
install-backups; the running app is offered Restart to update.

## Shell commands, freeze locations and Restart to update for 0.18.10

The event log of 9 to 13 October held five interrupted sends, all to Claude.
Three were followed 8 to 14 seconds later by a `!` command arriving in the
conversation, and a fourth a minute later. A probe recorded Claude Code
2.1.296's screen without submitting anything: once a message starts with `!`,
the input line reads `!  echo probe` between its rules, and the check before
Return accepted only `❯`. That check now accepts `!` too, but only when the
message itself starts with `!`. Ordinary text never submits in shell mode,
where it would run as a command. The recorded screen is a test fixture. A
fake Claude that redraws for shell mode takes `! git status` from the
composer; with the old check the same test times out with the text unsent.
Claude logs these commands as `<bash-input>` and `<bash-stdout>` rows, which
the chat showed raw; it now shows `! git status` and the output.

The same four days logged 27 freezes of 2 to 15 seconds, each with its length
and nothing else. The watchdog now samples the main thread once per freeze,
two seconds after a ping goes unanswered: it suspends the thread, walks its
frame pointers into memory reserved beforehand, resumes it, and only then
names the frames with dladdr and the Swift runtime's demangler. A sample
taken after the main thread replied is dropped, so an idle thread is never
blamed. Tests check that a sample names the function holding the main thread,
and that a real 3.5-second freeze is logged with the frozen function.

A newer build is found in three places: installed over the running app, staged
from Workspace tools, or offered by `build-and-package.sh`, which now writes
the new app's path to `updates/offered` when the app's data folder exists.
Of two copies of one build, the one needing least work wins. Restart backs up
and stages an offered build as Workspace tools does, then quits; the update
helper reopens the app after installing, and also after a failed install,
which leaves the previous app in place. Tests cover the choice of build, both
reopen paths of the helper, and the quit for an offered and an installed
build. The banner itself has no window test. It first appears once a build
newer than 0.18.10 exists.

The full suite ran 154 tests with the four opt-in tests skipped and no
failures, and the launcher checks passed. One full run before committing
failed the approval test in TerminalInteractionTests, which waits for the
terminal to take focus, and the terminal takes focus only while its window is
key. It passed alone three times, in seven of eight runs beside the stall
tests, and in the next full run. On 2026-10-13 the package was built from the
committed source: its stamp names 32abe18 with no uncommitted changes, its
signature verifies and its checksum matches. Packaging wrote its path to
`updates/offered`, which the running 0.18.9 does not read. It was installed to
~/Applications the same day, with 0.18.9 kept in install-backups.

## Scrollbar marker in dark appearance and keyboard-proof tests for 0.18.9

The crossbar that marks the reading position was filled with ink, which dark
appearance turns pale, #EBEAEA, while the terminal and the lime thumb keep
their colours. On the thumb it all but disappeared. It now takes a fixed ink
for marks on the signal colour, the AppKit side of the token SwiftUI already
used there. The scrollbar pixel test, recorded from 0.18.0 to 0.18.8 as a
failure peculiar to this Mac, had found it: this Mac runs dark appearance and
CI runs light. The test now renders both, and with the old colour it fails in
dark only.

The windowed interaction tests put a non-activating key panel in front, which
takes the keyboard from the app in use, and their event loops passed anything
typed on the Mac to the views under test. That was the stray letter in the
queued-question draft and the focus failures while keys were typed. The loops
now drop keyboard events; the tests' own keys go to the window directly and
never through the queue. A temporary probe queued a key the way typing
arrives: the new loop dropped it and the old loop put it in the draft, in
three runs of three.

Packaging keeps the newest three versions in `outputs/`, or
`M4IX_KEEP_BUILDS`, and removes older app, ZIP and checksum files, leaving
folders and other names alone. Removal was checked against scratch folders:
a newest current version, an older one, ZIP-only versions, unrelated names,
and evidence folders.

On 2026-10-12 the full suite ran 145 tests with the four opt-in tests skipped
and no failures, the first clean local run recorded since 0.15.0. Launcher
checks passed, and the run left the real event log untouched. On 2026-10-13
the package was built from the committed source: its stamp names c7287e2 with
no uncommitted changes, its signature verifies and its checksum matches. It
was installed to ~/Applications the same day, with 0.18.8 kept in
install-backups.

## The release in view in chat for 0.18.7 and 0.18.8

The release label lives in the terminal view, which the chat covers. "Show
terminal instead of chat" is not kept across launches, so after the restart
to 0.18.6 the window opened in chat and the version seemed gone. The chat now
shows the same label in the same corner. From 0.18.8 the choice of terminal
or chat is kept in preferences beside side by side, so the app opens as it
was left. Switching provider and ⌘L still return to chat, and that choice is
kept too. The full suite ran 145 tests: four opt-in skips and the known
scrollbar pixel failure.

## Calmer chat text and provider colours for 0.18.6

Sir found the chat too white to read. Running text was ink, #EBEAEA on
#141414 in dark appearance, about 15:1, and a full-width line ran past 120
characters. Chat text now uses a reading tone, #C2C0BD in dark and #3A3838 in
light, about 10:1, while bold and headings keep ink. The session chat's
column is 760 points instead of 900, about 100 characters a line. The shared
discussion keeps its own full-width layout.

Each provider's name and mark in a chat turn take its colour: Claude orange,
#D97757 in dark and #B5532F in light, and Codex teal, #56C2C9 and #0E7480.
The light values are deeper so the 12-point name still reads. Orange and teal
stay apart for every common colour vision, and teal is not taken for a link.
Hermes keeps ink.

The full suite ran 144 tests: four opt-in skips and the known scrollbar pixel
failure, with the two windowed TerminalInteractionTests failing while keys
were typed on the machine and passing when it was idle; their panel takes
keyboard focus.

## Chat text keeps its width for 0.18.5

On 2026-10-12 a Codex chat showed its messages a character or a word to a
line, running over the messages below, while their frames had the right
size. Since 0.18.1 a message measured itself in the container it draws
with, and SwiftUI asks for sizes it never places a view at, down to no width
at all. The last such size stayed in the container, and macOS no longer clips
a view to its frame. Messages now measure on a second layout of the same
text, so the one on screen only follows the frame. The test probes a laid
out conversation at widths of 0, 60 and 2,000 points; before the fix, a view
placed 664 points wide was left laying out at 708.

The full suite ran 143 tests: four opt-in skips and the known scrollbar
pixel failure.

## Paused conversations free their slots for 0.18.4

On 2026-10-12 Codex could not be used in other projects. Four sessions held
the four slots, every further one waited in the queue with its composer
locked, and only the toolbar said "Queued". A session keeps its slot while it
waits for input, so the queue never moved. Codex itself was healthy: its log
showed nothing arriving from the app.

While a launch waits and every slot is taken, the conversation unused longest
is paused. Its CLI stops, and the session returns to the state of one
restored at launch, resuming when it is next shown. Unused time counts
typing, being on screen and turns of four seconds or more; an idle Claude
redraws itself every half hour, so other output does not count. A
conversation is paused only after five unused minutes, off screen, at its own
input line, with no question, approval, queued text or Codex background
terminal, no shell running below its CLI, and a conversation History can
resume. One pauses at a time. A paused session that starts again clears its
old screen first, since that screen's input line would pass for the new CLI
being ready.

The waiting chat names the conversation being paused, or says that all slots
are in use and offers one more. Text typed straight into a CLI's own input
line and left unsent is lost if that conversation is paused: neither CLI's
input line can be read reliably, as both show placeholder text there.

The full suite ran 142 tests: four opt-in skips and the known scrollbar
pixel failure. The pause test fails without the screen reset.

## Agent activity in chat for 0.18.3

Tool calls show between replies. The reader keeps each call as a step with a
build-log title: Claude's own description of a command, the file a read or an
edit touched, a search's pattern, a page's host. Consecutive steps share one
row that summarises them by kind, counting a file once however often it was
read or edited, and opens to one line per step. While a turn runs, the
working line names the latest step. Claude logs a step as it starts; Codex
and Hermes log one when it ends, so for them the line trails by a step.

Before this the chat dropped every tool row, and a long task showed only
"is working" until the reply. Codex steps come from the items it completes,
which name the command and files, rather than from the script its own tool
calls wrap them in. A command Codex could parse becomes one step per part,
and a timer wait is not a step.

On 2026-10-12 the reader ran over real logs: this session's Claude log gave
459 steps in 66 rows, a Codex session 183 in 21 and a Hermes session 67 in
44. The row was rendered open and closed at 800 and 440 points, and a long
step truncates instead of wrapping.
The full suite ran 140 tests: four opt-in skips and the known scrollbar
pixel failure.

## Formatted replies in chat for 0.18.2

Replies show their Markdown structure. Bullets and numbers become hanging
indents, nested items step in under their parent, quotes carry a rule at the
left, and headings are set larger. Lists, quotes and headings stay inside the
reply's text view, so a selection still crosses them. Tables and dividers are
blocks of their own: a table keeps its columns' natural widths when it fits,
and otherwise its narrow columns stay whole while the wide ones share the
rest.

In the two weeks to 2026-10-12, half of Claude's longer replies contained a
bulleted list and a fifth a numbered one, all shown as raw text before.

On 2026-10-12 a reply using every construct was rendered at 800 and 440
points, and a real ten-item reply in dark and light appearance. The full
suite ran 137 tests: four opt-in skips, the known scrollbar pixel failure,
and one intermittent failure in the queued-question draft test, where an
extra character reached the draft; it passed on two of three reruns.

## Who wrote what in chat for 0.18.1

The chat view and Shared chat separate the speakers. Your messages sit in
blocks at the right, sized to their text; replies run full width under the
provider's mark, shown once for consecutive messages from the same speaker.
Message text now starts at its label: the chat text view's line padding was
never removed, because its initializer set it on the nil argument rather
than on the container in use.

On 2026-10-12 the chat layout test checked, at both widths, that your
messages end at the column's right edge and fit their text. Renders in dark
and light appearance were inspected. The full suite matched 0.18.0: 133
tests, four opt-in skips, and the same scrollbar pixel failure.

## Hermes as a third provider for 0.18.0

Hermes Agent joins Claude and Codex as a hosted provider. It runs from its
own home and active profile instead of a private profile, and the app only
reads that home: its session database supplies titles, ordering,
restoration, and the chat view, following a compressed conversation into
its continuation. The launcher starts `hermes chat --cli`, passes the
toolbar's reasoning level, resumes with `--resume`, opens `hermes model` to
log in, and reports `hermes auth status` for the configured provider. A new
conversation takes its ID from the banner Hermes opens with.

The composer sends only at Hermes's bare `❯`. Hermes marks its input in
every other state and numbers approval and confirmation choices inside
panels; either signal blocks sending on its own. While Hermes works, the
message waits in the field. Hermes sends no terminal notifications, so its
questions are read from the screen to mark the session. Side by side stays
Claude and Codex, Shared chat can send a reviewed task to Hermes, and the
narrow toolbar shows provider marks without names.

On 2026-10-12, 133 Swift tests ran with four opt-in tests skipped and one
failure, `TerminalScrollbackTests.testScrollbarDrawsVisibleThumbAtEachReadingPosition`,
a pixel check of the scrollbar marker that fails identically on the
unchanged 0.17.0 source on this Mac and passed in CI. Launcher checks
passed, including Hermes arguments, home, session ID validation, and
account states. The opt-in live test ran the installed Hermes 0.20.0
through the launcher and a hosted terminal, against a local test model in a
throwaway Hermes home, four times: the banner ID was bound, the message was
delivered, the approval was raised and refused by the composer, attention
was marked, the denial was answered, and the conversation reached History
and the chat view. The idle and approval screens in the unit tests were
captured from Hermes 0.20.0. Release packaging and signature checks passed
for 0.18.0 (build 47), installed in ~/Applications. The packaged app has
not been exercised with the user's own Hermes, whose Nous Portal login had
no access token, and the native checks listed for 0.17.0 remain open.

## Reviewed implementation tasks and update repair for 0.17.0

Shared chat now prepares a task for either provider through the existing
editable handoff form. The user writes the implementation task and reviews
the completed discussion before launching a separate conversation in its
project and account profile. Unsent room text and unfinished replies are not
included. Handoff recovery preserves whether the reference is a discussion
or a terminal excerpt, including older saved drafts.

Updates replace the running installation and remove successfully installed
staged copies. Restart disarms completed or outdated pending updates; an
explicit rollback still applies when quitting the session that staged it.
Backups flush cached discussions and include default and named-profile
project/discussion records without copying provider credentials. Local
installation defaults to ~/Applications and retains the previous app.
Packaged apps record the source revision and whether the checkout was dirty.

Regression checks cover signed app swaps, failed installation, rollback
copies, stale update markers, backup coverage, reviewed handoff delivery,
profile changes, and draft preservation. Verification logs and previews are
in `outputs/stabilization-2026-10-05/`. Native authenticated packaged-app
interaction remains a separate runtime check.

## Shared chat for 0.15.0

Claude, Codex, and the user can hold one shared discussion. The host runs
separate provider conversations, forwards only successfully completed replies,
and resumes each provider with the messages it has not yet received. The room
supports a bounded automatic exchange, direct @claude/@codex requests, Stop,
saved discussions, draft recovery, and separate project/account histories.
Closing the room or quitting stops the exchange; restoration never starts it.
This version is for discussion and project inspection, with implementation
remaining in the existing terminal conversations.

On 2026-10-03, the full Swift suite passed 90 tests with three opt-in tests
skipped. The first full-suite attempt reported two failures; its bounded
terminal output omitted the failure details. The complete logged rerun passed,
so the initial cause is unestablished. Launcher checks passed. The dedicated
authenticated shared-chat test completed four real replies, two from each
provider, including both session resumes, in 21.8 seconds. It requested no
tools or file changes and ran through the SwiftPM build.

The shared room was rendered and inspected at 840×760 and 720×620; four layout
tests passed again after the final toolbar and room adjustments. Release
packaging and signature verification passed for 0.15.0 (build 40). The new
package has not been installed or exercised through its shared-chat UI with
authenticated providers. Logs and previews are in
`outputs/shared-chat-verification/`.

## Side by side for 0.14.0

Claude and Codex can share the window, each provider's selected session in
its own pane with its own terminal, composer, draft, dictation target, and
dropped images. The pane with the keyboard drives the toolbar. A pane not in
use brings a new question into view without taking the keyboard, and takes
focus for it when that pane is used. Both visible sessions count as seen for
attention, prompt readiness, and restoration. The layout persists.

On 2026-10-02, 79 Swift tests ran with two opt-in tests skipped and no
failures, including the terminal focus and key routing tests, which use the
same deck. A hosted-session test starts both providers from their own panes
while Claude keeps the keyboard, and each fixture CLI receives only its own
prompt. A rendered SwiftUI window test finds two terminal decks, one per
provider, with automatic focus only in the pane in use, at 1440 by 820 and at
the 960 by 600 minimum. Clicking between panes and answering a real approval
in the pane not in use were not exercised with authenticated providers.

## Dictation for 0.13.0

The composer takes dictation from the microphone, started and finished with
Caps Lock or the microphone button. Recognized words stream into the draft
of the session on screen and are saved with it once they settle; nothing is
sent until Return. Transcription runs on device: SpeechTranscriber where it
covers the language, otherwise the system dictation model. Dictation
finishes when the app deactivates or the conversation changes, and refuses
to start in a build without microphone usage text, which macOS would end.

On 2026-10-02, 77 Swift tests ran with two opt-in tests skipped and no
failures. The opt-in speech test transcribed synthesized speech through the
same feed and recognizer the microphone uses. SpeechTranscriber returned the
sentence exactly, with 24 progressive updates, settling 0.2 to 0.3 seconds
after the audio ended; the system dictation model returned it with two word
errors. No speech-recognition authorization was needed. Microphone capture,
the permission prompt, Caps Lock, and the Swedish model download were not
exercised by automated checks and need a person at the packaged app. The
production signing path now requests the audio-input entitlement; like the
rest of that path it is unexercised without a Developer ID certificate.

## Production workspace controls for 0.12.0

The workspace tools now combine ten production capabilities: named provider
profiles; a bounded and cancellable session queue; Git change review against
session start snapshots; configurable Swift, launcher, and release checks;
repeatable workflows with explicit agent review and completion gates; durable
text and image draft recovery; handoffs enriched with project notes, open tasks,
Git changes, and recorded checks; provider setup diagnostics; session resource
and lifecycle controls; and staged app updates with a retained rollback copy.
New-session prompts use the terminal input path, so delivery is visible to the
recovery system and task text is not exposed in process arguments.

Checks and Git inspection run away from the UI thread. Command output and
runtime are bounded, cancellation terminates the command process group, and
workflow checks record source fingerprints so a passing result becomes stale
after relevant project files change. Quiet terminals remain a status signal,
not evidence of task completion. Agent review and final workflow decisions
require user action.

The release build completed on 2026-10-02. The Swift test suite was not rerun
for this release; earlier integration work exposed queue-related failures that
were addressed in the launch transition before the release build. Runtime
checks against authenticated providers and the installed packaged app remain
unverified for 0.12.0.

## Fresh conversation on launch for 0.11.11

Each launch starts one blank conversation in the last-used project with the
last-used provider. Previous conversations remain restored and idle until
selected. Repeated startup callbacks do not create extra conversations, and
an unavailable project folder does not redirect the CLI to another folder.

On 2026-10-02, 65 Swift tests ran with one optional live-provider test skipped
and no failures. Both providers were exercised with inert CLI fixtures, and
the hosted SwiftUI window verified one fresh chat alongside two idle restored
chats. Launcher checks and signed release packaging passed. Authenticated
provider tests were not rerun for this update.

## Position marker and release label for 0.11.10

A contrasting crossbar identifies the exact viewport position even when the
proportional thumb fills most of the track. A faint release label sits in the
lower right corner of the terminal area.

## Scrollbar position visibility for 0.11.9

The scrollbar thumb now uses the app's lime signal color against its ink track
and fills more of the narrow control. Its position maps from the oldest output
at the top to the live end at the bottom.

## Scrollbar and terminal focus for 0.11.8

The host owns one scrollbar control with matching drawing and hit geometry.
It sits beside the terminal, independent of SwiftTerm's native scroller and
renderer layout. Track clicks, dragging to both ends, wheel scrolling, window
resizing, and accessibility navigation are covered by AppKit event tests.

Live approvals, unnumbered menus, and confirmation prompts bring the terminal
to the latest output and take focus once per question. Returning to the normal
prompt restores message focus. Deferred composer focus requests check the
live terminal state before moving focus, preserving drafts and allowing the
reader to inspect history while the same question remains open.

On 2026-10-01, 63 Swift tests ran with one opt-in provider test skipped and no
failures. Launcher checks passed. Native key-window tests launch inert Claude
and Codex fixtures, deliver arrow-down and Return through the responder chain,
and check the exact bytes received by each PTY. Composite pixel checks verify
the thumb before and after answering, using the same layer-backed containment
as the app. Preview images are in outputs/scroll-focus-verification. These
fixtures exercise host routing; authenticated provider tests were not rerun.

## Scrollback repair for 0.11.2

Historical prompt glyphs could trigger the CLI input cover and black out the
conversation below them. The cover now applies only at the live bottom of
the terminal and lets pointer and scroll events reach the terminal. Live
terminals retain 10,000 lines rather than SwiftTerm's 500-line default.

Six regression tests cover both providers' historical prompts, partial
scrolling, returning to the live input, pointer routing, and long history.
The performance check now uses a hosted terminal with 10,000 lines. A fast
status read uses the live viewport; when scrolled back, menu checks still
read the active screen instead of the historical prompt on screen.

On 2026-09-30, 43 Swift checks ran with one opt-in skip and no failures after
excluding image tests that require macOS services unavailable in the command
sandbox. The full suite confirmed three such image/clipboard cases fail in
this environment. Launcher checks and release packaging passed. Debug
live-screen read latency was 1.53 ms at the 95th percentile. Interactive
scrolling in the packaged update remains to be verified after installation.

## External release preparation for 0.11.1

Swift checks passed on 2026-09-30: 42 tests, one opt-in test skipped, zero
failures. Launcher isolation checks passed. The packaged 0.11.1 app passed
real Claude and Codex prompts, images, handoff, durable history, resumption,
and shutdown. Its local idle sample measured 0.96% CPU and 101 MB resident
memory. These measurements do not certify other machines or workloads.

Packaging now supports Developer ID signing, hardened runtime, notarization,
stapling, Gatekeeper checks, and SHA-256 checksums. The local package and
checksum passed verification. The production path has not been exercised:
this Mac currently has no Developer ID Application certificate.

The GitHub repository is public under MIT. Sir selected source distribution
on 2026-09-30 and explicitly excluded paid Apple signing from the current
release. GitHub supplies source archives; local and CI packages use ad hoc
signing. Notarization and clean-machine Gatekeeper verification are future
work if signed app downloads are introduced.

## Verification for 0.10.4

Shared briefs, owned tasks, editable handoffs with durable history, and isolated Git worktrees are implemented. Task completion and branch integration remain explicit user decisions.

Automated checks cover concurrent hosted processes, project routing, cancellation and draft recovery, bounded commands and history, shared worktree context, restoration, shutdown, and interface layout. Terminal stress tests measure responsiveness under concurrent output.

The packaged release passed real Claude and Codex prompts, cross-provider handoff, conversation restoration, image delivery, and shutdown. A five-second idle sample with both terminals open measured 0.35% CPU and 95 MB resident memory on the development machine; this is a local sample, not a guarantee for every machine or workload. Extended provider checks also passed multiple images and image delivery after resizing.

GitHub CI runs Swift tests, launcher checks, release packaging, and artifact upload. Authenticated provider checks are opt-in local checks because CI has no user credentials.
