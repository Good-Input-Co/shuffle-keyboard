# Shuffle Keyboard input

Every tap, hold, flick and drag that Shuffle Keyboard understands, and what each
one does.

"Precision surface" is trackpad mode: the whole keyboard becomes a trackpad for the
pointer.

| Task | Touch | Keyboard |
| --- | --- | --- |
| Shuffle Keyboard | Tap a text field | — |
| Precision surface | Tap the trackpad mark at the space bar's right end | — |

## Shuffle Keyboard

### Text fields

| Input | What happens |
| --- | --- |
| Tap a text field | The keys rise from the screen's bottom edge. |
| Leave the text field | The keys slide down and away. |
| Tap a text field while the keys are closing | The keys rise again from where they are. |

An application can also close the keys. With Kadunce, the card workspace, the keys
close when you put away or close the window you were typing in.

### Tray entry

The keyboard has an entry in the system tray, called Keyboard. If you have
Temperance, the status bar, its Control Center can show the same entry.

| Input | What happens |
| --- | --- |
| Tap or click the entry, with the keys down | The keys rise. If a text box was ready for typing, you type into it. |
| Tap or click the entry right after you sign in | The keys rise, but they type nothing until you tap a text box. |
| Tap or click the entry, with the keys up | The keys slide down and away. |
| Click another text box with a mouse, after opening the keys here | The keys stay, or come back with the next text box, until you close them. Needs Kadunce. |

### Hide key

Hide is the key at the bottom right, with a small keyboard on it.

| Input | What happens |
| --- | --- |
| Tap Hide | The keys slide down and away. |
| Tap Hide in trackpad mode | The keys slide away and trackpad mode ends. |
| Activate Hide with a screen reader | It's called "Put the keyboard away", and closes the keys. |

Caps Lock and the symbols stay as you left them the next time the keys open. Shift,
Ctrl and Alt are turned off.

### The strip

The strip above the keys has a short line in it. Drag it to lift the keys off the edge,
so they float over your windows. Floating keys also have a mark at each corner.

| Input | What happens |
| --- | --- |
| Drag the keys up by the strip | They come off the edge and float. |
| Drag floating keys by the strip | They go where you take them, up to the edges of the display. |
| Let floating keys go at the bottom edge | They dock there. While you hold them there, a mark shows the place they'll take. |
| Drag a corner of floating keys | They get larger or smaller. The opposite bottom corner stays still until the keys reach the side of the display. Made small enough, they change to a phone's layout, and back when you make them larger. |
| Double-tap the strip of floating keys | Changes to a phone's layout, or back to full size. |
| Type on small floating keys | The letter also shows above your finger. |
| Scroll what's under floating keys | Only the keys' outlines show until it stops. |

### Keys

The letters follow your language
([`KEYBOARD-CONTRACT.md`](KEYBOARD-CONTRACT.md) § Languages). The keys make no sound and don't vibrate.

The Tette Dot is the key with a white dot, right of the space bar.

| Input | What happens |
| --- | --- |
| Tap a letter, digit or mark | Types it when your finger lifts, or when another finger lands, whichever comes first. Letters stay in order when your thumbs overlap. |
| Slide from one character to another before lifting | Types the one you lift from. Off the characters, it types nothing. A slide down is a flick (§ Flicks). |
| Slide from Shift to a letter | Types it as a capital. |
| Slide from `123` to a symbol | Types it, and the letters come back. |
| Hold Shift, Ctrl, Alt or `123` and tap other keys | It applies to each of them until you lift it. |
| Start a sentence | Shift lights up and the first letter is a capital. Tap Shift first for a small one. |
| Tap the space bar twice quickly after a word | Types a period and a space if the application shares its text with the keyboard. Otherwise it types two spaces. |
| Tap the space bar after a symbol, or tap `'` | Types it, and the letters come back. Not in a terminal. |
| Touch the edge of floating keys, beside a key | Works the nearest key. |
| Tap between two letters | Types the likelier of the two after the letters you just typed. The middle of a letter always types that letter. |
| Tap the same key twice quickly | Types it twice. |
| Hold a, e, i, o, u, n, c, s or y | Its accents appear above it, or below it if floating keys have no room above. Slide to one and lift to type it. Which keys have them, and in what order, follows the language: Polish adds l and z, and Spanish the period and slash for `¡` and `¿`. |
| Lift above the accents, or below the held key | Types nothing. |
| Lift without sliding | Types the accent nearest your finger. |
| Hold any other key but Delete or the space bar | Works once, when your finger lifts. It doesn't repeat. |
| Tap Shift | Shifts the next key: a capital letter, or a mark's Shift character, such as `<` from comma. Shift then turns off. |
| Tap Shift, Ctrl or Alt again before the next key | Turns it off. |
| Double-tap Shift | Turns on Caps Lock. Letters stay capitals until you tap Shift again. |
| Tap Shift with Caps Lock on | Turns off Caps Lock. |
| Tap `123` | Shows the symbols until you tap `ABC`. Shift, Ctrl or Alt waiting for the next key turns off. |
| Tap `ABC` | Shows the letters. |
| Tap Emoji, on the symbols layer | Shows the emoji in place of the upper three rows. The bottom row's first key reads `ABC`; tap it to return to the letters. |
| Tap an emoji | Types it. The emoji stay open. |
| Swipe across the emoji, or tap a category | Scrolls them sideways. |
| Tap Delete | Deletes the character before the cursor. The letters and symbols have a Delete key; the emoji don't. |
| Hold Delete still | Keeps deleting until you lift your finger, first characters, then words. |
| Tap Go | Enter: a new line, or whatever Enter does in that application. |
| Tap Esc, on the symbols layer | Esc. |
| Tap Tab | Tab. It moves between fields in applications where the Tab key does. |
| Tap the space bar | A space. Its right end is the trackpad mark (§ Precision surface). |
| Tap Ctrl or Alt | It lights up and applies to the next key, then turns off. |
| Double-tap Ctrl or Alt | It stays on until you tap it again or the keys close. With Ctrl on, tapping Z three times undoes three steps. |
| Tap Ctrl, then C, X, V or Z | Copy, cut, paste or undo, as the application defines them. |
| Tap Ctrl, Alt or Shift together, then another key | Sends that shortcut to the application. Ctrl, Shift, C copies in a terminal, and Ctrl, Shift, Z redoes. |
| Try a desktop shortcut, such as Alt, Tab | Nothing happens on the desktop. These keys reach only the application you're typing in. |
| Tap Shift, then Go, Tab or the space bar | Shift+Enter, Shift+Tab or Shift+Space, as the application defines them: in most chat boxes a new line without sending, and the previous field. |
| Tap the Tette Dot | Whatever the bare Meta key opens in Plasma. |
| Press a key with a screen reader | Does what a tap does. Keys that show a symbol have a name to read out, and Shift, Ctrl and Alt say whether they're on. |

**Capitals.** They don't come by themselves in passwords, addresses, numbers, terminals or
at the sign-in screen. The very first letter in a field gets one only if the application
asks for capitals or shares its text. To turn this off, set `autoCapitalizationEnabled`.

**Taps between two letters** are corrected only in English, and only if the application
asks for capitals at the start of a sentence. Qt and Chromium applications do. Terminals
and Firefox don't. To turn this off, set `nearMissesCaught`.

### Flicks

Most keys show a small gray character above their own. Flick the key down to type
it. The gray character grows toward the key's center as your finger moves, and it's
ready when it has fully grown, nearly half a key's height down. Lift to type it. A
move that is mostly sideways isn't a flick.

| Input | What happens |
| --- | --- |
| Flick the top row's letters down, Q to P in English | 1 to 0. |
| Flick A to L down | `!` `@` `#` `$` `%` `^` `&` `*` `(`. |
| Flick Z to M down | `)` `~` `` ` `` `€` `£` `§` `…`. Other languages have their own quotation marks here. |
| Flick comma, period or slash down | What Shift types with it: `<` `>` `?`. |
| Flick a mark on the symbols layer down | What Shift types with it: `_` `+` `{` `}` `\|` `:` `"` `~` `?`. |
| Flick `123` down, or `ABC` on the symbols layer | Esc. |
| In a phone's layout, flick the period or a key behind `123` down | The small character on it. Every mark from the full layout is there. |
| Move down less than a full flick, then lift | The key's own character, as a tap types it, even if your finger has left the key's bottom edge. |

With Shift, Ctrl or Alt waiting for the next key:

- **A flicked character** ignores Shift, which stays on for the key after it. Ctrl
  and Alt apply to it.
- **Esc from `123`** uses all three, so Shift+Esc and Ctrl+Alt+Esc work if the
  application has a use for them.

### Caret trackpad

The space bar moves the text cursor.

| Input | What happens |
| --- | --- |
| Hold the space bar still for a third of a second | The key labels fade, and moving your finger anywhere moves the text cursor. No space is typed. |
| Slide along the space bar | The same, with no wait. The distance your finger moves sets how far the cursor goes, not how fast it moves. |
| Move sideways | Left or right, one character per step. |
| Move up or down | Up or down, one line per larger step. |
| Tap Shift, Ctrl or Alt first, then move | Applies to every step: Shift selects text, and Ctrl moves by words. It turns off when you lift. |
| Lift | The cursor stays where it is and the key labels return. |
| Start on the trackpad mark | Turns on trackpad mode instead. |

Each step is an arrow key, so this works wherever arrow keys do, terminals
included. A computer without a touchscreen has no trackpad mark.

### Delete

| Input | What happens |
| --- | --- |
| Drag left from Delete | Marks the characters before the cursor, one more for each step your finger moves. The key shows how many. Anything you had selected is let go of first, and its characters are counted first. |
| Drag past the start of the text | The number stops there, and counts down as soon as you turn back. An emoji, an accented letter and a line break each count as one. |
| Slide back toward Delete | Unmarks them, one step at a time. Back at the key, nothing is marked. |
| Lift after a drag | Deletes the marked characters. |
| Hold Delete, then drag left | It stops repeating and starts counting. |
| Flick left from Delete | Deletes the word before the cursor. If the application shares no text, as with Konsole, it deletes one character. |

Not every application tells the keyboard about its text:

| Where | What a drag left from Delete does |
| --- | --- |
| An application that shares no text, such as a terminal | Marks nothing. The key shows a number, and lifting deletes that many characters. The number can go past the start of the text, because the keyboard can't see where that is. |
| An application that doesn't say where its cursor went, such as Firefox | The number stops at the start of the line. Delete then joins that line to the one above, and the next drag goes on. |
| No text field in use | Sends the same keys as marking and one Delete. An X11 application deletes what is marked. In Shuffle's Files it selects a file and stays in the folder. In Dolphin it selects one and goes back a folder. |

Until a drag has marked something in a field, one that begins at the start of a line works
as in a terminal.

The word is deleted with `Ctrl+Backspace`, or `Ctrl+W` in a terminal. "Terminal"
here means a text field that tells KWin it's one.

### A physical keyboard

| Input | What happens |
| --- | --- |
| Hold a key on an attached keyboard | It repeats as it always does. No accents open, whether the keys on screen are up or down. |

With Kadunce, tapping a text field doesn't open the keys for 10 minutes after you
type on a physical keyboard. The Keyboard entry in the tray opens them at any time.

## Precision surface

This is trackpad mode. The trackpad mark is the small outlined rectangle at the
space bar's right end.

Turning it on and off:

| Input | What happens |
| --- | --- |
| Tap the trackpad mark | The keys dim and the whole keyboard becomes a trackpad. The keys stay up while you use it. |
| Tap the trackpad mark again | Back to typing. |
| Tap Hide or the tray entry in trackpad mode | The keys close and trackpad mode ends. The next text field brings the keys back for typing. |

With Kadunce, trackpad mode also ends when Kadunce closes the keys.

Using it:

| Input | What happens |
| --- | --- |
| Move one finger | Moves the pointer. |
| Tap one finger | Clicks. |
| Hold one finger still, then move | Presses and drags, to select text or move an item. Lifting lets go. |
| Move two fingers | Scrolls. |
| Tap two fingers | Right-clicks. |

Usually the trackpad works at once, with nothing to allow. If KWin doesn't let the
keyboard move the pointer directly, Plasma asks for permission the first time. It
also shows its remote-control notice while trackpad mode is on. Until you allow it,
the trackpad shows a message saying that it has no pointer access.
