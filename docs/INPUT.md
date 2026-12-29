# Shuffle Keyboard input

Every input Shuffle Keyboard handles, destination by destination, and what you
see it do. Other documents link here instead of describing inputs.

| Task | Touch | Keyboard |
| --- | --- | --- |
| Shuffle Keyboard | Tap a text field | — |
| Precision surface | Tap the trackpad mark at the space bar's right end | — |

## Shuffle Keyboard

### Text fields

| Input | What happens |
| --- | --- |
| Tap a text field | The keys rise from the screen's bottom edge. |
| Leave the text field, or the application puts the keys away | The keys slide down and away. Asked for again on the way out, they come back from where they are. |

### Tray entry

The keys' entry in the system tray, called Keyboard. Where Temperance is
installed, its Control Center can show the same entry.

| Input | What happens |
| --- | --- |
| Tap or click the entry, with the keys down | The keys rise for the window in use; a text box that was ready keeps the focus. Straight after signing in, with nothing ready, they still come up, and typing goes nowhere until a text box is tapped. |
| Tap or click the entry, with the keys up | The keys slide down and away, as Hide puts them. |
| Click another text box with a mouse, with the keys brought up here | They stay, or come back with the next text box, until you put them away. This needs Kadunce. |

### Hide key

| Input | What happens |
| --- | --- |
| Tap Hide | The keys slide down and away. Hide stays live while the trackpad is latched, and ends the latch. |
| Activate Hide with a screen reader | "Put the keyboard away" puts the keys away. |

### The strip

The strip above the keys, with a short line in it. Floating keys have a corner
drawn at either end as well.

| Input | What happens |
| --- | --- |
| Drag docked keys up by the strip | They come off the edge into your hand and float over the windows. The line rises twice to say so, the first three times the keys come up at most, until you do it. |
| Drag floating keys by the strip | They go where you take them, as far as the display's edges. |
| Let floating keys go at the bottom edge | They dock there. While you hold them there, the place they will take is marked. |
| Drag either corner of floating keys | They grow and shrink, as far as the display has room; the bottom corner across from it stands still until the display's side is reached. Pulled in far enough they change to a phone's layout, and pulled out they change back. |
| Double-tap the strip of floating keys | A phone's layout, or back to full size. |
| Type on small floating keys | The letter shows again above your finger. |
| Scroll the work beneath floating keys | Only their outlines show until it rests. |

### Keys

| Input | What happens |
| --- | --- |
| Tap a letter, digit or mark | Types it as your finger lifts, or as soon as another finger lands, whichever comes first. Overlapping thumbs keep their order. |
| Slide from one character to another before lifting | Types the one you lift from. Off the characters nothing is typed. A slide down is a flick (§ Flicks). |
| Slide from Shift to a letter | Types it as a capital. |
| Slide from `123` to a symbol | Types it, and the letters return. |
| Hold Shift, Ctrl, Alt or `123` and tap other keys | It applies to each of them, until you lift it. |
| Begin a sentence | Shift lights by itself and the first letter is a capital. Tap Shift first for a small one. Not in passwords, addresses, numbers, terminals or the sign-in screen, nor for the first letter where the application neither asks for capitals nor shares its text, and it can be turned off with `autoCapitalizationEnabled`. |
| Tap the space bar twice quickly after a word | A full stop and a space, where the application shares its text with the Keyboard; two spaces elsewhere. |
| Tap the space bar after a symbol, or tap `'` | Types it, and the letters return. Not in a terminal. |
| Touch the edge of floating keys, beside a key | The nearest key's. |
| Land between two letters while writing English | The likelier of the two after the letters just typed. The middle of a letter always types that letter. Only where the application asks for capitals at a sentence's start, as Qt and Chromium do and terminals and Firefox do not, and it can be turned off with `nearMissesCaught`. |
| Tap the same key twice quickly | Types it twice. |
| Hold a, e, i, o, u, n, c, s or y | Its accents appear above it, or below where floating keys have no room above. Slide to one and lift to type it; lift off them to type nothing. Which keys have them, and in what order, follows the language ([`KEYBOARD-CONTRACT.md`](KEYBOARD-CONTRACT.md) § Languages): Polish adds l and z, and Spanish the period and slash for `¡` and `¿`. In every language but English the likeliest is under the finger. |
| Hold any other key but Delete or the space bar | Types it once, as your finger lifts. There is no repeat. |
| Tap Shift | The next key is shifted: a capital letter, or the ANSI shift of comma, period or slash, `<` `>` `?`. Shift then lets go; tapping it again first cancels it. |
| Double-tap Shift | Caps Lock: letters stay capitals until Shift is tapped again. |
| Tap Shift with Caps Lock on | Caps Lock and Shift both let go. |
| Tap `123` | The symbols layer replaces the letters until `ABC` is tapped. A pending Shift, Ctrl or Alt lets go. |
| Tap `ABC` | The letters return. |
| Tap Emoji, on the symbols layer | The emoji panel replaces the three upper rows. The bottom row's first key reads `ABC`; tap it to return to the letters. |
| Tap an emoji | Types it. The panel stays. |
| Swipe across the emoji panel, or tap a category | The panel scrolls sideways. |
| Tap Delete | Deletes the character before the cursor, on every layer. |
| Hold Delete still | Keeps deleting until you lift your finger, by characters and then by words. |
| Tap Go | Enter: a new line, or whatever Enter does in that application. |
| Tap Esc, on the symbols layer | Esc. |
| Tap Tab | Tab, as a key press, so it moves between fields where Tab does. |
| Tap the space bar | A space. Its right end is the trackpad mark (§ Precision surface). |
| Tap Ctrl or Alt | It lights and applies to the next key, then lets go. Tapping it again first cancels it. |
| Double-tap Ctrl or Alt | It stays on for every key, as Caps Lock does for Shift, until it is tapped again or the keys go away: Ctrl held, Z three times undoes three steps. |
| Tap Ctrl, then C, X, V or Z | Copy, cut, paste or undo, as the application defines them. Keys reach the application being typed into, not the desktop's own shortcuts. Any other key makes its own chord, and Shift and Alt combine the same way, so Ctrl, Shift, C copies in a terminal and Ctrl, Shift, Z redoes. |
| Tap Shift, then Go, Tab or the space bar | Shift+Enter, Shift+Tab or Shift+Space, as the application defines them: in most chat boxes a new line without sending, and the previous field. |
| Tap the Tette Dot | Whatever the bare Meta key opens in Plasma. |
| Press a key with a screen reader | Does what a tap does. Keys drawn as a sign go by name, and Shift, Ctrl and Alt say whether they are on. |

### Flicks

A key with a small grey character above its own types that character when
flicked down. As the finger moves down, the grey character grows into the
key's centre, and the flick types once it has fully grown, nearly half a key's
height down. A move mostly sideways is not a flick.

| Input | What happens |
| --- | --- |
| Flick the top row's letters down, Q to P in English | 1 to 0. |
| Flick A to L down | `!` `@` `#` `$` `%` `^` `&` `*` `(`. |
| Flick Z to M down | `)` `~` `` ` `` `€` `£` `§` `…`. Other languages have their own quotation marks here ([`KEYBOARD-CONTRACT.md`](KEYBOARD-CONTRACT.md) § Languages). |
| Flick comma, period or slash down | Its ANSI shift: `<` `>` `?`. |
| Flick a mark on the symbols layer down | Its ANSI shift: `_` `+` `{` `}` `\|` `:` `"` `~` `?`. |
| Flick `123` down, or `ABC` on the symbols layer | Esc. A pending Ctrl, Alt or Shift goes with it, so Shift+Esc and Ctrl+Alt+Esc work as the application binds them. |
| In a phone's layout, flick the period or a key behind `123` down | The small character on it: every mark the full layout types is there. |
| Move down less than a full flick, then lift | The key's own character, as a tap, even if the finger has left the key's bottom edge. |

A flick types its character unchanged, ignoring Shift, and a pending Shift stays
pending. Esc from `123` is a key press rather than a character, so it takes the
pending modifiers with it.

### Caret trackpad

| Input | What happens |
| --- | --- |
| Hold the space bar still for a third of a second | The keys go quiet, their labels nearly gone, and the whole key block moves the text cursor. Nothing is typed. |
| Slide along the space bar | The same, at once, with no wait. The steps count from where the finger landed, so the same slide moves the cursor as far however quickly it is made. |
| Move sideways | Left or Right, one character per step. |
| Move up or down | Up or Down, one line per larger step. |
| Tap Shift, Ctrl or Alt first, then move | Each step carries it: Shift selects as the cursor moves, and Ctrl moves by words. It lets go at lift. |
| Lift | The cursor stays where it is and the keys return. |
| Touch the trackpad mark | Latches the precision surface instead of starting the caret trackpad. |

Every step is an arrow key, so it moves the cursor wherever arrow keys do,
terminals included. A computer without a touchscreen has no trackpad mark.

### Delete

| Input | What happens |
| --- | --- |
| Drag left from Delete | The characters before the cursor are marked, one more for each step the finger moves. The key shows how many in place of its arrow. What was selected before is let go of, and its characters are counted first. |
| Drag past the start of the text | The number stops there, and counts down as soon as the finger turns back. An emoji, an accented letter and a line break each count as one. |
| Slide back toward Delete | Marks come off one step at a time. Back at the key, nothing is marked. |
| Lift after a drag | The marked characters are deleted. |
| Hold Delete, then drag left | The repeat stops and the count begins. |
| Flick left from Delete | Deletes the word before the cursor, as Ctrl, Backspace does in that application, or Ctrl, W in a terminal. One character where the application shares no text, as Konsole does not. |
| Drag in an application that does not share its text, such as a terminal | Nothing is marked: the count on the key says how many, and lifting sends that many Backspaces. Where its text starts isn't known, so the number goes on past it. Until a drag has marked something in a field, one begun at a line's start works the same way. |
| Drag in an application that doesn't say where its cursor went, such as Firefox | The number stops at the start of the line. Delete then joins it to the line above, and the next drag goes on. |
| Drag with no text field in use | Sends the same keys as marking and one Delete. An X11 application deletes what is marked. Shuffle's Files selects a file and stays in its folder; Dolphin selects one and goes back one folder. |

### A physical keyboard

| Input | What happens |
| --- | --- |
| Hold a key on an attached keyboard | It types its own character, repeating as any held key does. No accent chooser opens, with the keys up or down; the accents are on the keys on screen (§ Keys). |

## Precision surface

| Input | What happens |
| --- | --- |
| Tap the trackpad mark at the space bar's right end | The keys dim and the whole keyboard becomes a trackpad. The keys stay up, whatever the pointer does, until the mark is tapped again or they are put away. |
| Tap the trackpad mark while latched | Back to typing. |
| Tap Hide, or the tray entry, while latched | The latch ends and the keys slide away, and they stay away. The next text field brings them back for typing. |
| Latch for the first time | The trackpad works at once, with no prompt and no remote-control notice. Where KWin does not trust the Keyboard with the pointer, Plasma asks once and shows its notice while latched, and the surface says so until permission is given. |
| Move one finger | Moves the pointer. |
| Tap one finger | Clicks. |
| Hold one finger still, then move | Presses and drags, to select text or move an item. Lifting lets go. |
| Move two fingers | Scrolls. |
| Tap two fingers | Right-clicks. |
