# How the keyboard works

How Shuffle Keyboard looks, how its keys are laid out and sized, when it opens and
closes, and how it works with KWin, Kadunce and the desktop's panels.
[INPUT.md](INPUT.md) lists every tap and drag.
[FEASIBILITY.md](FEASIBILITY.md) says why it's built on KDE's Plasma Keyboard.

- [What we add, and what Qt and KWin do](#what-we-add-and-what-qt-and-kwin-do)
- [How it looks](#how-it-looks)
- [Floating keys](#floating-keys)
- [Layout](#layout)
- [Height](#height)
- [Editing](#editing)
- [Trackpad mode](#trackpad-mode)
- [Showing and hiding](#showing-and-hiding)
- [The bottom of the screen](#the-bottom-of-the-screen)
- [Rules for changes](#rules-for-changes)
- [Not yet included](#not-yet-included)

Kadunce shows windows as cards. Shuffle for Plasma is a desktop that bundles this
keyboard. Neither is needed.

## What we add, and what Qt and KWin do

The fork decides the layout, the height, the gestures, trackpad mode, the look, and
when the keys open and close. It has no input engine. What you type gets to an
application like this:

| Step | A plain key | A key with Ctrl or Alt, or Shift with a key that types no letter |
| --- | --- | --- |
| 1 | Goes to Qt Virtual Keyboard | Skips Qt Virtual Keyboard |
| 2 | Plasma Keyboard's input-method client passes the result to KWin | The same client passes it to KWin as a key press with its modifiers |
| 3 | KWin delivers it to the application | KWin delivers it to the application |

"A key that types no letter" is Go, Tab, the space bar, Esc, Delete or an arrow. Qt
and KWin handle keymaps and application compatibility.

The keyboard is designed for touchscreens of 10 to 13 inches.

## How it looks

The keyboard follows [Itasca](https://github.com/Good-Input-Co/kadunce/blob/main/docs/ITASCA-VISUAL-LANGUAGE.md),
the visual language all the parts share. Color, type, space, shape, depth and
motion come from there.

The keys sit on a card at the bottom of the screen, over the window above it. They can
also float ([below](#floating-keys)). They look the same either way.

| Part | Value |
| --- | --- |
| Card, with Kadunce | A pane of glass with a hairline border |
| Card, without Kadunce or at the sign-in screen | `#141414` with a hairline border, or the light Plasma style's own color (below) |
| Keys | Black keycaps, in the proportions of the one in inputOS's mark. Go is the same cap in white |
| Labels | Ghost White, `#F8F8FF`, on any glass and any Plasma style |
| Corners | 10 px, at the top of the card only |
| Space at the sides | 10 px left and right, the same as Kadunce's default gap. More on a screen bigger than a tablet's ([below](#height)) |
| Space at the bottom | None. A gap there would only cost key height |
| Strip above the keys | 26 px, with a short line you lift the keys by |

- **The glass** shows what's behind it, softened, with its colors kept and its brightness
  held so that the labels read. It's dark over dark work and light over light work. Docked
  keys keep the tone they had while they rise or close.
- **A key moves like a real one.** It sinks as you touch it and springs back when you let
  go, even on the quickest tap. Shift, Ctrl or Alt waiting for the next key stays down with
  its line lit. One that is locked on also has a light.
- **Other keycaps.** `keycaps` in the settings file can also be `clear` or `solid`. Without
  glass, docked keys are solid unless you choose `clear`.
- There is no accent color. Don't add toolbars that are always there.
- The line in the strip doesn't close the keys. The Hide key does.
- The strip is also kept for word suggestions, which don't exist yet.

### Light and dark

With Kadunce, the glass decides (above). Without it, the card follows the Plasma style, as
the desktop's panels do. It doesn't follow the colors that applications use.

- It uses the dark colors above unless the Plasma style is light and its text reads
  clearly on it, at 4.5:1 or better (WCAG AA).
- On a light style, the card uses the style's window color and the labels use its
  text color. Hairlines, fills and the trackpad are mixed from those two, so a label
  always reads on what's behind it.
- The accents pop-up uses the style's view color if the labels read on it, or the
  card's color if they don't.
- At the sign-in screen the keys are always dark.

## Floating keys

Docked keys stand on the bottom edge, and the window you're typing in makes room. Floating
keys lie over your windows, which keep their size and place. You lift the keys off the edge
by the strip, and dock them there again ([INPUT.md](INPUT.md) § The strip). The layout, the
gestures and what each key does are the same.

**Each display has its own answer.** The keys open there the way you left them there. Until
you choose:

| Display | The keys open |
| --- | --- |
| One you can touch | Docked |
| One you can't | Floating, at a size for a display on a desk |
| The sign-in screen | Docked |

KWin ties each touchscreen to one display and doesn't say which, so the keyboard reads KWin's
touchscreens and follows its rule (`touchscreen.h`). There is one difference. When a tablet's
own display is off, KWin gives its touch panel to the monitor, and the keyboard doesn't count
that monitor as one you can touch. KWin also says which display the keys will open on
(`scripts/keys-seat.js`), so they're drawn right for it from the first frame.

- **They take no room.** No window changes size, and the dock and panels stay.
- **Without glass,** each key is a pane of the card's color that shows a little of what's
  behind it. The card between them is fainter.
- **While you scroll what's under them,** only the keys' outlines show.
- **You choose the size,** from keys of 11 mm up to the full width of the display, or to keys
  of 21 mm if that is smaller.
- **Made smaller still,** they change to a phone's layout, ten keys across, so no key gets
  too small to hit. Esc, Tab, Ctrl and Alt are behind `123` there. After you tap Ctrl or Alt,
  the letters come back, and the key shows where `123` was until you tap a letter.
- **Each display remembers** their place and size, also when its scale changes. They never
  leave the display.

**They stay where you put them,** even if the line you're typing goes under them. The window
never moves for them, and they never move under a finger. They step aside in two cases:

- As they open, if they would cover the field and you haven't touched them yet. The next time
  they open, they're back in their place.
- Whenever the line needs it, if you've never placed them on that display (`StepAside.qml`).

Only Kadunce tells the keyboard where the line is. Without it, or in an application that
doesn't say where its cursor is, they stay put.

**On a computer without any touchscreen,** the keys are for a mouse:

- They have no trackpad mark.
- They never open by themselves, only from the tray entry or something else that asks for
  them.

The keyboard looks for a touchscreen in udev's record as it starts (`touchscreen.h`). It
can't ask KWin, which counts any program that may move the pointer as one. For the same
reason, the keyboard doesn't ask to move the pointer there.

**How it's built**

- `FloatingLook.qml` has every size, strength, distance and time they're drawn and moved by.
  `FloatingPlace.qml` has the sums that place them.
- KWin puts a keyboard's panel at the bottom center and nowhere else. So the panel of
  floating keys is a speck that takes no touch, and the keys are drawn on a surface attached
  to it (`KeysSurface`).
- KWin doesn't tell programs where it put a panel. A KWin script that the keyboard loads
  (`scripts/keys-seat.js`) says it on the session bus (`KeysSeat`). It reads and moves nothing
  else, and the keyboard listens only to KWin.

## Layout

The keys form a block 12.5 units wide, centered on the card. The space at either
side is where your hands hold the device. Every character key is one unit wide,
except the slash, which fills the end of its row.

| Row | Keys, with widths in units | First letter starts at |
| --- | --- | --- |
| 1 | `123` 1, Q to P, Delete 1.5 | 1 |
| 2 | Tab 1.25, A to L, Go 2.25 | 1.25 |
| 3 | Shift 1.75, Z to M, comma, period, slash 1.75 | 1.75 |
| 4 | Ctrl 1.5, Alt 1.5, Space 6.5, Tette Dot 1.5, Hide 1.5 | |

The gap between T and Y, where your hands meet, is at the card's center. Delete, Go,
the slash and Hide all end on the same right edge. There is no Caps Lock key, right
Shift, arrow key or permanent number row.

**Don't change** the width, the key spacing or the row offsets without a new typing
test. [FEASIBILITY.md](FEASIBILITY.md) § Row geometry has the last one.

The table shows English. The letters change with the language (§ Languages below), which
you choose in System Settings, on the **On-Screen Keyboard** page under Keyboard. That
page is not the **Virtual Keyboard** page, where you choose which keyboard Plasma starts.

What the special keys look like:

| Key | Label |
| --- | --- |
| Delete | A left arrow |
| Go | "Go", dark text on muted Ghost White. It's Enter |
| Shift | "Shift". A double tap is Caps Lock |
| Space | "Space", with the trackpad mark at its right end |
| Tette Dot | A plain white dot, the same one that Tettegouche, the search app, uses |
| Hide | A keyboard above a small down arrow |

The Tette Dot does what the bare Meta key does in Plasma. The keyboard reads that
from KDE's global shortcuts each time, so it isn't tied to one application.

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
French gets QWERTZ. The width, key spacing and row offsets are the same in
every language, and the digits and marks stay in their places. A tenth letter in the
home row takes one unit from Go. Every accented letter of the language is on a
held key, the likeliest under the finger, so holding and lifting types it.

Japanese, Chinese and Korean are not listed: writing them takes a list to pick
words from, which the keyboard doesn't have. On such a system the keys type
plain letters.

### Second characters

Most keys show a second character, small and gray, above their own. A flick down
types it ([INPUT.md](INPUT.md) § Flicks).

| Keys | Second characters |
| --- | --- |
| Top row, Q to P | `1` to `0` |
| Home row, A to L | `!` `@` `#` `$` `%` `^` `&` `*` `(` |
| Bottom row, Z to M | `)` `~` `` ` `` `€` `£` `§` `…` |
| Comma, period, slash | `<` `>` `?`. Shift types these too |
| `123` | Esc, which is where a physical keyboard has it |

### Symbols and emoji

`123` replaces the letters with symbols, and reads `ABC` while they show:

| Row | Keys |
| --- | --- |
| 1 | The digits, and Delete |
| 2 | Esc in place of Tab, then `-` `=` `[` `]` `\` `;` `'` `` ` `` `/`, and Go |
| 3 | Emoji in place of Shift, then `!` to `)` |
| 4 | The same as for letters |

A flick down on a mark in row 2 types `_` `+` `{` `}` `|` `:` `"` `~` `?`.

Emoji replaces the upper three rows with a grid that scrolls sideways, under a row
of categories. The bottom row stays, with `ABC` first, to return to the letters.
There is no Delete key while the emoji show.

No layer may change the card's shape, or have keys that overlap or are cut off, or
gaps between them.

## Height

The card is 44% of the screen's height, or taller if the keys would otherwise be
under 16 mm. You can't change it.

| Screen | Key height | Card height |
| --- | --- | --- |
| 13-inch tablet | About 17 mm | 44% of the screen |
| Surface Go | 16 mm | About half the screen |
| 10.1-inch tablet, 16:10 | About 15.6 mm, limited by its width | 53% of the screen |
| A tablet held upright | Less, limited by its width | |
| A bigger screen, such as a monitor | About 16 mm | 80 mm, as on the 13-inch tablet |
| A screen that doesn't report its size | | 44% of the screen, up to 352 px |

- The docked card is never bigger than on a 13-inch tablet: 284 by 80 mm, or 1260 by 352 px
  on a screen that doesn't report its size. It stands in the middle of the bottom edge.
- The card never grows past the point where 12.5 square keys fill its width.
- A character key is as wide as it is tall. If 12.5 square keys don't fit, every key
  gets narrower by the same amount.
- `src/qml/KeySizing.qml` has the sums, and `autotests/qml/tst_keysizing.qml` tests
  them.

**Why 44%:** at 45%, the space left above the keys was shorter than the smallest
window a browser allows on a 13-inch tablet.

**With more than one display,** KWin chooses which one the keys open on. The card is
sized for that display and never reaches onto the one beside it. When displays
change, the card first takes the width of the narrowest one. It takes its own
display's width once that is known (`InputPanelWindow::standingWidth`).

## Editing

You edit with the keys themselves: slide along the space bar to move the text
cursor, drag left from Delete to remove text, or tap Ctrl, Alt or Shift before
another key. [INPUT.md](INPUT.md) § Keys, § Caret trackpad and § Delete give the
details.

Typing also has some habits from a phone: a capital at the start of a sentence, two spaces
for a period, sliding to the right key, and the letters coming back after a symbol. They
depend on what the application says about its text field. None of them changes a word you've
already typed.

- **A tap between two keys** types the likelier letter. A table of how English letters follow
  one another (`src/nextletter/make.py`) decides, and it's fixed when the keyboard is built.
  Only the last two letters are looked at.
- **The number on Delete** is what is marked, if the application says what stands before the
  cursor (`src/qml/DeleteMarks.qml`). For that, the text before the cursor is kept in memory
  while you write in the field (`src/qml/TextBefore.qml`), and never where a password may be
  asked for.
- **Nothing you type is learned, stored or sent.**

These keys reach only the application you're typing in. Desktop shortcuts such as
Alt+Tab don't work from them.

## Trackpad mode

Tapping the trackpad mark, at the space bar's right end, turns the whole keyboard
into a trackpad for the pointer. The program and [INPUT.md](INPUT.md) call it the
precision surface; § Precision surface there lists what each touch does.

- The keys dim and don't type. They stay up, whatever the pointer does.
- The trackpad covers the keyboard, below the strip.
- The mark lights up and still works. So does Hide, which isn't dimmed.
- Tapping the mark again goes back to typing.
- Hide, the tray entry, or Kadunce closing the keys also ends trackpad mode. The keys
  then stay closed until something asks for them.
- A touch that starts on the mark is for trackpad mode. A touch anywhere else on the
  space bar types a space or moves the text cursor.
- The trackpad has no desktop gestures and doesn't edit text.

### How it moves the pointer

The keyboard uses KWin's fake-input protocol, so there is nothing to allow and no
remote-control notice. KWin offers that protocol only to a program whose desktop
entry asks for it and gives the program's full path. The keyboard's entry does both.

If KWin doesn't offer the protocol, the keyboard uses the desktop's RemoteDesktop
portal. That also happens if it was built without `plasma-wayland-protocols`. With
the portal:

- Plasma asks for permission the first time, and names the keyboard as
  `org.shuffle.Keyboard`.
- Plasma shows its remote-control notice while trackpad mode is on. Turning trackpad
  mode off gives the pointer back.
- Until you allow it, the trackpad shows a message instead of moving the pointer.
- If the portal restarts or the permission is taken away, the message returns. Your
  next touch asks again.

## Showing and hiding

The keys open when you tap a text field or their entry in the system tray. They
close with Hide, the tray entry, or when typing ends. The tray entry has no menu. The
keyboard implements the tray protocol directly, because the program loads no widget
toolkit.

### When the keys move

The keys rise from the bottom edge of the screen and slide back into it.

| What happened | What the keys do |
| --- | --- |
| A text field asks for them | They rise. If a dock is at the bottom, they first wait until it has made room (§ The bottom of the screen) |
| You tap Hide or the tray entry | They close at once |
| Typing ends, or an application closes them | They wait 150 ms, then close. Moving from one field to the next often closes one and opens the other, and this wait keeps the keys still |
| You tap the Tette Dot | Only Hide can close them for the next 1.2 s. What the dot opens, usually Search, can take that long to be ready for typing |
| They're asked for while closing | They rise again from where they are |
| KWin takes their window away for a moment and shows it again within the same wait | They stay where they were |

The keys move at Plasma's animation speed. At the fastest setting they appear and
disappear at once.

### Straight after signing in

The tray entry leaves the focus where it is, so you type into the text box that was
ready. Straight after signing in, before you've touched any text field, KWin doesn't
show the keys for that request. The keyboard then takes the focus with an invisible
field, which makes KWin show them, and gives the focus back when the keys close.

### A request that KWin drops

KWin 6.8.1 ignores an application's request for the keys if it arrives just before
the field counts as active, which is when Qt sends it. So 150 ms after a field
becomes active, the keyboard checks whether the keys are showing. If they aren't, and
KWin would show them for the last touch, it asks KWin directly (`showKeysForField` in
`src/keysrequest.h`). If KWin did show them for that field, the keyboard doesn't ask
again, so keys that an application or Kadunce closed stay closed.

### Kadunce

Kadunce, the card workspace, moves the window you're typing in to make room for the
keys. They use the D-Bus interface `co.goodinput.Kadunce`:

| Message | From | When |
| --- | --- | --- |
| `keyboardHeading` | The keyboard | Before the keys move, and when you tap Hide. It says where the keys will stop and when. Kadunce moves the window with them and resizes it once, at the end |
| `raiseKeyboard` | The keyboard | When you ask for the keys, from the tray entry or trackpad mode. Kadunce keeps the keys closed when nobody asked for them, so this tells it that you did |
| `keysGlass` | The keyboard | When the card's shape changes. Kadunce draws the glass, because only the compositor can see what's behind the keys, and answers whether it's drawn |
| `keysGlassTone`, `keysGlassHere` | Kadunce | When the glass turns light or dark, and when Kadunce starts or stops |
| `typingLineMoved`, `workScrolled` | Kadunce | For floating keys: where the line you're typing is, and that you're scrolling what's under them |
| `keysSentAway` | Kadunce | When the window you typed in was put away or closed, and the next one didn't ask for the keys. The keyboard closes them as Hide does, and the dock returns after them |

While docked keys rise or close, the glass follows the top of their input region, which is
sent with the frame it belongs to.

Without Kadunce, the keyboard asks KWin for the keys directly.

### Starting and stopping

KWin starts and stops the keyboard. The keyboard exits with the KWin that started it:

- **You sign out:** the keyboard gives back the bottom of the screen, waits at most
  one second for an answer, and has exited within three seconds.
- **KWin crashes:** the keyboard exits too and doesn't reconnect. The new KWin starts
  its own keyboard, so there is only ever one.

### The bottom of the screen

On Shuffle, a dock called the Bottom Surface usually sits at the bottom of the
screen. The keyboard asks it to move before the keys rise, and tells it when they've
gone. `bottomsurfacecoordinator` in `src/` does this, over the session bus name and
interface `co.goodinput.BottomSurface`:

1. When KWin shows the keys, the keyboard calls `yieldRegion`.
2. It follows `dockExtentChanged`, and the keys rise once the dock has given up its
   space. If that takes more than 450 ms, they rise anyway.
3. When the keys are out of sight, it calls `releaseRegion`.

It asks only when keys are on screen. A request for keys isn't enough, because KWin
can turn it down.

The dock mustn't come back too early, so `releaseRegion` waits:

| Case | Wait |
| --- | --- |
| The keys closed | 150 ms, in case the next field opens them again |
| You tapped the Tette Dot | Up to 1.65 s |
| KWin hid the keys while they were still sliding out | Until they're out of sight and 150 ms more. It waits at most 1.5 s for them |

Other cases:

- **The keys are on another display.** The dock stays where it is, and the keys don't
  wait for it.
- **The keys float.** The dock stays. The keyboard gives the space back as you lift the
  keys, and asks for it again as they dock.
- **The dock refuses or is slow to answer.** The keyboard leaves every panel alone.
- **There is no Bottom Surface.** Plasma's bottom panels are set to autohide while the
  keys are up. They get their own setting back as soon as the keys have gone.
- **The keyboard crashes or is killed while the keys are up.** It saves the panels'
  settings to disk before it changes any, and puts them back the next time it starts.

While you use the desktop, the keyboard never stops to wait for an answer from the
dock or the panels, so a busy desktop doesn't delay typing. It puts nothing in the
dock's space. The dock's side is in the `shuffle` repository, in
`docs/BOTTOM-SURFACE-CONTRACT.md`.

## Rules for changes

- Build on Qt Virtual Keyboard, Plasma Keyboard's input-method client and KWin's text
  input. Don't write an input engine unless those can't do what this page asks.
- Test in Qt and KDE applications, GTK, browsers, Chromium or Electron, and terminals.
- Don't release with any of these: lost characters, wrong characters, lost focus,
  noticeable delay, keys that don't reliably open and close, or a keyboard that moves
  or resizes any window except the one Kadunce moves to make room.
- One touch never does two things. Pointer, editing, typing and system gestures each
  have their own.
- Support the lock and sign-in screens only where the system offers a safe way to.

## Not yet included

- Autocorrect or word suggestions
- Swipe typing
- Dictation
- Custom dictionaries or AI writing
- Languages other than English, or input methods such as those for Chinese
- Emoji search, a choice of skin tones, or an emoji font

One of these can come from software the system already has, if typing stays reliable.

There is room for two of them: word suggestions would go in the strip above the
keys, and dictation would take the Emoji key's place, with the emoji behind it.
