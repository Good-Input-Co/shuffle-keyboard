# Shuffle Keyboard

Shuffle Keyboard is a touch keyboard and precision pointer for Plasma. On a
supported 10–13 inch touch device it types into any application and points at
anything, with no physical keyboard or mouse. This document
describes the Keyboard; [`INPUT.md`](INPUT.md) lists every input it handles and
what each does.

## What it owns

The Keyboard decides the layout, height, precision surface, showing and hiding,
and presentation. It has no input engine of its own. A touched key goes to Qt
Virtual Keyboard, Plasma Keyboard's input-method client hands the result to
KWin, and KWin delivers it through the application's own text-input path. Qt and
KWin handle locale, keymaps and application compatibility.
[`FEASIBILITY.md`](FEASIBILITY.md) records why this base was chosen.

The precision surface moves the pointer as the Keyboard itself, through KWin's
fake-input protocol. KWin offers that protocol only to the program its desktop
entry names in full, and the Keyboard's entry asks for it. The pointer then
moves with no prompt and no remote-control notice, just as the keys type. Where
KWin does not offer it, the surface falls back to the desktop's RemoteDesktop
portal. Before its first portal call the Keyboard names itself to the portal as
`org.shuffle.Keyboard`. Plasma then asks once, by that name, and shows its
remote-control notice only while the surface is latched.

## The card

This section is the Keyboard's local page in the suite's visual language,
Itasca, whose one core sheet is Kadunce's `docs/ITASCA-VISUAL-LANGUAGE.md`:
colour, type, space, shape, depth and motion come from there, and the card
and its keys are picks from those layers.

The keyboard is a card with rounded top corners and a hairline border, which its
keys and the precision surface share. Docked and floating it has one look, and
only size and place set the two apart. Docked, it keeps a 10 px gutter, the
same as Kadunce's cards, at the left and right only. It sits flush with the
screen's bottom edge and lies over the window above, since a gutter there would
only cost rows.

- Where Kadunce runs the card is a pane of glass: the work beneath, softened, its
  colours kept and its brightness held to a range the labels read over. The
  glass is dark over dark work and light over light work. On their way up or
  down docked keys keep the tone they had, since the edge they rise from says
  nothing of the work they will lie over.
- Where it does not run, and at the sign-in screen, a docked card is plain:
  `#141414`, or the style's own light surface (below).
- Each key is a black keycap, cut in the proportions of the one in inputOS's
  mark, with Ghost White `#F8F8FF` labels whichever way the glass has turned and
  whatever the Plasma style. Go is the same cap in white. `keycaps` in the
  settings file also takes `clear` and `solid`; without glass docked keys are
  solid but for `clear`.
- A keycap moves as a real one does: it sinks into its well at the touch and
  springs back when let go, and the quickest tap still shows. One in force for
  the next key (Shift, Ctrl, Alt) stays down with its line lit; one locked on
  has a light as well.
- There is no accent colour, and there are no permanent toolbars.

A card without glass follows the Plasma style, as the desktop's panels do, not
the colours programs use. It uses the dark colours above unless the style is
light and its text reads on it (WCAG AA, 4.5:1). Then the surface is the
style's window colour, the labels its text colour, and every hairline, fill and
the trackpad are mixed from those two, so a label and what it sits on always
come from the same style. The accents' pop-up stands on the style's view colour
where the labels read on it, and on the card's own colour where they do not. A
style that keeps its panels dark under light programs keeps the keys dark. At
the sign-in screen the keys are always dark.

Its top strip, 10 px above a 6 px band and 10 px below it, is kept clear for
word predictions, which the Keyboard does not offer yet (§ Not yet included).
A short line in it is what the keys are lifted by (§ Floating keys). It does
not put them away; the Hide key does.

## Floating keys

Docked keys stand on the bottom edge, and the window typed into makes room.
Floating keys lie over the windows, which keep their size and place. The person
lifts the keys off the edge by the strip and docks them there again
([`INPUT.md`](INPUT.md) § The strip); how they were left is how they come up
next. The layout, the gestures and every key's meaning are the same.

On a computer without a touchscreen the keys are for a mouse: they float until
the person docks them, first at a size for a display on a desk, and have no
trackpad mark. They never come up by themselves there, only from the tray entry
or what else asks for them. The touchscreen is looked for in udev's record as
the Keyboard starts (`touchscreen.h`), since KWin counts any program that may
move the pointer as one, and the Keyboard does not ask to move it there, or
every program would be told of a touchscreen. The sign-in screen keeps them
docked.

- They take no room. No window resizes, and the dock and every panel stay.
- Without glass (§ The card) each floating key is a pane of the card's surface that the work
  beneath shows through a little, with the card fainter between them.
- While that work is scrolled, only the keys' outlines show.
- Their size is the person's, from keys of 11 mm to ones that fill the
  display's width, or of 21 mm where that is less. Pulled in further they
  change to a phone's layout, ten keys across, so no key gets too small to hit;
  pulled out they change back. A double tap on the strip does the same. In it
  Esc, Tab, Ctrl and Alt wait behind `123`; a Ctrl or Alt tapped there brings
  the letters back and shows where `123` was, until its letter comes.
- Place and size are kept for each display, and hold when its scale changes.
  They never leave the display.
- Where the person puts them they stay, also when the line typed on runs in
  under them. Only as they come up, before anyone has touched them, do they
  step aside for a field they would cover, and the next time they are
  raised they are back in their place. Keys never placed on that display step
  aside for the line whenever it needs it (`StepAside.qml`). The window never
  moves for them, and they never move under a finger. Only Kadunce tells the Keyboard where that
  line is; without it, and in an application that does not say where its
  cursor is, they stay where they were put.

`FloatingLook.qml` holds every size, strength, distance and time they are drawn
and moved by, and `FloatingPlace.qml` the sums that place them.

KWin seats an input panel at the bottom centre and nowhere else. So the panel
of floating keys is a speck that takes no touch, and the keys are drawn on a
surface that hangs from it (`KeysSurface`). KWin tells its clients nothing of
where it seats a panel, so a KWin script the Keyboard loads says it on the
session bus (`scripts/keys-seat.js`, `KeysSeat`); it reads and moves nothing,
and the Keyboard listens only to KWin.

## Layout

The key block is the original footprint: twelve and a half units wide and
centred in the card, with the card's surface clear at either side, where the
hands hold the device. Every character key is one unit, at one pitch on every
row, except the slash, which fills the bottom row's end. Q begins at 1 unit, A
at 1.25 and Z at 1.75: the home row a quarter unit right of the top row and the
bottom row a further half. This puts the gap between the hands, between T and
Y, at the card's centre ([`FEASIBILITY.md`](FEASIBILITY.md) § Row
geometry). Changing the footprint, pitch or stagger takes new evidence, not a
preference.

| Row | Keys, with widths in units |
| --- | --- |
| 1 | `123` 1, Q to P, Delete 1.5 |
| 2 | Tab 1.25, A to L, Go 2.25 |
| 3 | Shift 1.75, Z to M, comma, period, slash 1.75 |
| 4 | Ctrl 1.5, Alt 1.5, Space 6.5, Tette Dot 1.5, Hide 1.5 |

Delete, Go, the slash and Hide end on one right edge, and none of them moves a
letter. There is no Caps key, no right Shift, no arrow key and no permanent
number row.

Labels:

- **Delete** is a left arrow with a stem.
- **Go** is Enter. It fills the home row's gap and is muted Ghost White with
  dark text.
- **Shift** carries one-shot Shift and Caps.
- **Hide** is a keyboard over a downward chevron.

Every letter, the comma, the period and the slash show a second character
small and grey above their own, and a flick down types it
([`INPUT.md`](INPUT.md) § Flicks). The top row carries the digits, the home row
`!` to `(`, and the bottom row `)` `~` `` ` `` `€` `£` `§` `…`, then the
comma, period and slash their ANSI shifts `<` `>` `?`, which Shift also types.
`123` carries Esc the same way, small and grey above it, since it sits where a
keyboard puts Esc.

### Languages

The letters follow the language chosen in Languages, on the keyboard's settings
page, or the system's language until one is chosen. The page lists only
languages the keys are written for, and one is in use at a time.
`src/qml/KeyLanguages.js` holds them:

| Language | Letters | What a flick down changes |
| --- | --- | --- |
| English, British and American | As in the table above | |
| German | QWERTZ | `„` `“` in place of `~` `` ` `` |
| French | AZERTY, with M ending the home row and an apostrophe after N | `«` `»` in place of `~` `` ` ``, `°` on M |
| Spanish, of Spain and Mexico | Ñ after L | `«` `»` in place of `~` `` ` ``, `¿` on Ñ, `¡` in place of `£` |
| Portuguese, of Brazil and Portugal | Ç after L | `º` on Ç |
| Italian | As English | `«` `»` in place of `~` `` ` `` |
| Dutch | As English | |
| Polish | As English | `„` `”` in place of `~` `` ` `` |

Any other system language gets the American keys, as does Canadian French; Swiss
French gets QWERTZ. The footprint, pitch and stagger are the same in every
language, and the digits and marks stay in their places. A tenth letter in the
home row takes one unit from Go. Every accented letter of the language is on a
held key, the likeliest under the finger, so holding and lifting types it.

Japanese, Chinese and Korean are not listed: writing them takes a list to pick
words from, which the keyboard does not have. On such a system the keys type
plain letters.

The Tette Dot is a plain white dot with no text label, the same dot
Tettegouche draws. It sits right of the space bar and stands for whatever the
person has bound to the bare Meta key, read live from KDE's global shortcuts
rather than tied to a named applet.

The space bar is the widest key and carries the trackpad mark at its right end.
[`INPUT.md`](INPUT.md) § Keys says what each key does.

`123` swaps the letters for one symbols layer, and reads `ABC` while it shows.
Its top row holds the digits. Its home row holds Esc in Tab's place, then the
marks the letters leave out, `-` `=` `[` `]` `\` `;` `'` `` ` `` `/`, each with
its ANSI shift small and grey above it for a flick down: `_` `+` `{` `}` `|`
`:` `"` `~` `?`. Its bottom row holds Emoji in Shift's place, then `!` to `)`.
Delete is Backspace on every layer. The layer keeps the card's shape, with no
overlap, clipping or dead gaps.

Emoji swaps the three upper rows for an emoji panel, a sideways-scrolling grid
under a row of categories. The bottom row stays, its first key reading `ABC`
to return to the letters.

## Height

The card is 44% of the screen's height wherever that gives keys at least 16 mm
tall, and the person cannot change it. Where Kadunce runs, it moves the window
in use up to make room (§ Showing and hiding), so shorter keys would win back no
screen. At 45% the room left above the keys was shorter than a browser makes
itself, so a screen that already reaches 16 mm keeps 44%: on a 13-inch tablet
the keys are about 17 mm.

Keys are never under 16 mm where the screen is wide enough to hold them.
Where 44% would give smaller keys, as on a 10-inch tablet, the card grows until
they reach 16 mm, about half a Surface Go's height. It never grows past the
size at which twelve and a half square keys still fit inside the card's
gutters, so it takes no height the keys cannot use. Width sets the ceiling:
16 mm on a Surface Go, about 15.6 mm on a 10.1-inch 16:10 tablet, which takes
53% of its height to get there, and less on a tablet held upright. A screen
that does not report its size keeps 44%. `src/qml/KeySizing.qml` holds the
rule and `autotests/qml/tst_keysizing.qml` proves it.

The four rows set the key height, and a character key is as wide as it is tall.
Where twelve and a half square units would not fit inside the card's gutters,
every key narrows together until they do, and the pitch stays one on every row.

With more than one display, the card and its keys are sized for the display the
keys stand on, which the compositor chooses. The card is as wide as that display
and never wider, so it never reaches onto the display beside it: when the
displays it lies on change, it takes the narrowest display's width first, and
the width of the one it stands on once that is known
(`InputPanelWindow::standingWidth`).

## Editing

Editing is on the keys, not beside them:

- **The caret trackpad.** Holding the space bar, or sliding along it, turns the
  key block into a surface that moves the text cursor with arrow keys, so it
  works wherever arrow keys do, terminals included.
- **The delete scrub.** A drag left from Delete marks characters to delete; a
  flick left deletes a word. The number on the key is what is marked, wherever
  the application says what stands before the cursor
  (`src/qml/DeleteMarks.qml`).
- **Modifier chords**: Ctrl, Z undoes and Ctrl, Shift, Z redoes, as the
  application defines them. A pending Shift, Ctrl or Alt reaches the
  application with every key that types no letter, Go, Tab, the space bar,
  Esc, Delete and each caret step, so keybinds such as Shift+Enter work and
  Shift with the caret trackpad selects. Double-tapped, Ctrl or Alt stays on
  until tapped again or the keys go away. Keys reach the application being
  typed into; the desktop's own shortcuts, such as Alt+Tab, do not hear them.

Writing has the habits a phone teaches: a capital at the start of a sentence,
two spaces for a full stop, a slide to the right key, and the letters back after
a symbol. They rest on what the application says of its text field, and none of
them changes a word already typed.

A letter that lands between two keys goes to the likelier one. How likely comes
from a table of how English letters follow one another (`src/nextletter/make.py`),
fixed in the build, and only the last two letters are looked at for it. For the
number on Delete, what stands before the cursor is held in memory while its
field is written in (`src/qml/TextBefore.qml`), and never where a password may be
asked for. Nothing typed is learned, stored or sent.

There is no history scrub. [`INPUT.md`](INPUT.md) § Caret trackpad and
§ Delete give each input.

## Precision surface

The trackpad mark at the space bar's right end latches the whole keyboard as a
trackpad; [`INPUT.md`](INPUT.md) § Precision surface lists what each touch
does. While latched, the keys dim and do not type, and they stay up whatever the
pointer does. The mark stays live and lit, and Hide stays live and undimmed.
Putting the keys away, with Hide or the tray entry, ends the latch, and they
stay away until they are next asked for. The surface is the keyboard's
full footprint below the top strip. Through the portal, latching asks for
pointer control and ending the latch gives it back. Until the portal grants
pointer control, the surface says it has none instead of pointing. If the
portal ends that control, because it restarted or the permission was withdrawn,
the surface says so again and the next touch asks afresh.

The mark and the caret trackpad share the space bar and do not overlap: a touch
that begins on the mark latches the pointer, and a touch anywhere else on the
space bar types a space or moves the text cursor. The precision surface leaves
the desktop's own touch gestures to the desktop, and editing to the keys
(§ Editing).

## Showing and hiding

The keys come up when a text field is tapped, and when their entry in the system
tray is tapped with them down; tapped with them up, it puts them away. The entry
implements the tray protocol directly, since this process loads no widget
toolkit. It has no menu.

A raise from the tray entry leaves the focus on a text box that is ready to be
typed into. Only a cold start needs more: straight after signing in, before any
text field has been touched, the compositor's request alone shows nothing. The
Keyboard then borrows the focus with an invisible field until the keys go, and
the focus returns to where it was.

KWin 6.8.1 throws away an application's request for the keys when it arrives a
moment before the field counts as active, which is when Qt sends it. So 150 ms
after a field arrives, if the compositor would show keys for the last touch but
shows none, the Keyboard asks it directly, as an application focusing its own
field would (`showKeysForField` in `src/keysrequest.h`). Where the compositor
showed them for that field, nothing more happens, even if they have gone again:
keys the application or Kadunce put away stay away.

They rise from the screen's bottom edge on their own and go back into it,
whether the Hide key, the tray entry, the end of typing or the application put
them away. Keys going because typing ended, or because an application asked the
compositor to put them away, leave before the window goes. They wait 150 ms
before setting off, because a field that lets go is often handing over to the
next one, as a browser's boxes do; then nothing moves. For 1.2 s after a tap on
the Tette Dot nothing but the Hide key moves them or takes their window, because
what it opens, usually Search, can take its field that late; the keys stay up
and the dock stays where it is. If no field has taken them by then, they go as
they would have. Asked for again on the
way out, they come back from where they are. A window taken away while its keys
were still on screen, as a handover can do for a frame or two, and shown again
within that same wait, keeps its keys where they were rather than rising from
the edge again.

Where a dock holds the bottom of the screen, they rise only once it has left
and given up its room (§ The bottom of the screen).

Their travel follows Plasma's animation speed, so they keep pace with the rest
of the desktop. At the fastest setting they arrive and leave at once.

Before each motion with a destination, and on a press of the Hide key, the keys
tell Kadunce where they will rest and when (`keyboardHeading` on
`co.goodinput.Kadunce`). Kadunce moves the window in use with them, and
resizes it once, at rest, not every frame.
Without Kadunce, nothing answers and nothing changes. When Kadunce sends the
keys away (`keysSentAway` on `co.goodinput.Kadunce`), because the window typed
into was put away or closed and the next one's field did not ask for them, they
go as the Hide key sends them and the compositor hides them once they are out,
so the dock returns after them. For floating keys Kadunce also says where the
line being typed on is (`typingLineMoved`) and that the work under them is being
scrolled (`workScrolled`). Kadunce draws the glass under the keys: the compositor
alone can see what is behind them. The Keyboard tells it the card's shape on the
surface the keys are drawn on (`keysGlass`, sent only when that shape changes;
`KeysGlass`), is answered whether the glass is drawn, and hears when it turns
light or dark (`keysGlassTone`) and when Kadunce comes or goes
(`keysGlassHere`). Docked keys on their way up or down say nothing more: the
glass goes by the top of their input region, which is sent with the frame it
belongs to. A request for the keys
made on the person's behalf, from the tray entry or the precision surface, goes
through Kadunce when it is running, so Kadunce knows it was asked; otherwise it
goes to the compositor directly.

KWin starts and stops the Keyboard, and the Keyboard exits with the compositor
that started it. When the session ends it hands the bottom of the screen back,
waiting no more than a second for an answer, and is gone within three seconds,
so it never delays a sign-out. If KWin crashes, the Keyboard exits with it
rather than reconnecting. The KWin that comes back starts its own Keyboard, so
only one ever holds the tray entry and the bottom of the screen.

### The bottom of the screen

The region follows keys on screen, not requests for them. While keys are shown,
the Keyboard asks the Bottom Surface for the region, and the surface decides
what giving it up means. Keys standing on a display other than the one the
surface presents on ask nothing of it and do not wait for it: the dock stays
where it is. So do floating keys, which give the region back as they are lifted
and ask for it again as they dock. The region goes back once the keys have gone. When the
compositor hides the keys, the region waits as long as the keys do before it
goes back (150 ms, or up to 1.65 s after the Tette Dot), so a field handing over
to the next one never brings the dock back in between. Keys the compositor hid
that are still sliding out keep the region until they are out of sight, and it
goes back 150 ms after that, never more than 1.5 s later. A
surface that refuses, or is slow to answer, still holds the region, and the
Keyboard leaves every panel alone. Only where no Bottom Surface is on the bus at
all do Plasma's bottom panels autohide while the keys are up and return to their
previous hiding mode afterwards. Those modes are kept on disk before any panel
changes, so a Keyboard that crashed or was killed with the keys up puts them
back the next time it starts. None of this waits for the surface or the shell to
answer, so a busy desktop never holds up the keys. `bottomsurfacecoordinator`
implements this whole boundary. It finds the surface on the session bus as
`co.goodinput.BottomSurface`, asks for the region with `yieldRegion`, gives it
back with `releaseRegion`, and follows `dockExtentChanged` so the keys rise only
once the band has given up its room. The surface's side is the Bottom Surface
contract in the `shuffle` repository. The Keyboard puts nothing of its own on
the surface's band, so windows stop at the band.

## Engineering constraints

- Build on the chosen foundation: the Keyboard's own layout and gestures over
  Qt Virtual Keyboard, Plasma Keyboard's input-method client and KWin's
  text-input delivery. Build no input engine unless mature system
  infrastructure cannot meet this contract.
- Verify Qt/KDE, GTK, browsers, Chromium/Electron and terminals.
- Treat as blockers: dropped characters, wrong keymaps, focus loss, meaningful
  latency, unreliable show and hide, or a keyboard that moves or resizes any
  window other than the one Kadunce moves to make room.
- Keep pointer, editing, keyboard and system gestures in explicit,
  non-overlapping ownership.
- Support lock and sign-in surfaces only where the system API permits safe
  integration.

## Not yet included

The Keyboard does not implement autocorrect, prediction, swipe typing,
dictation, custom dictionaries, AI writing, a multilingual IME or emoji
infrastructure. The emoji panel only commits the characters it shows; it has no
search, no skin tones beyond what each character carries, and no font of its
own. Mature system capability may be integrated where it does not compromise
input reliability.

The layout leaves room for later work. Predictions take the card's
top strip. Dictation takes the Emoji key's place, and the emoji panel moves
behind it.

## Acceptance

A supported touch device types quickly without loss or wrong mapping, with
two thumbs overlapping. It moves the text cursor from the space bar and deletes
by scrub, enters and leaves the precision surface without focus loss, points
and edits reliably, and returns immediately to typing. The pass is
[`PHYSICAL_ACCEPTANCE.md`](PHYSICAL_ACCEPTANCE.md).
