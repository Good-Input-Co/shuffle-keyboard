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

### Hide key

Hide is the key at the bottom right, with a small keyboard on it.

| Input | What happens |
| --- | --- |
| Tap Hide | The keys slide down and away. |
| Tap Hide in trackpad mode | The keys slide away and trackpad mode ends. |
| Activate Hide with a screen reader | It's called "Put the keyboard away", and closes the keys. |

Caps Lock and the symbols stay as you left them the next time the keys open. Shift,
Ctrl and Alt are turned off.

### Keys

The layout is English QWERTY. The keys make no sound, don't vibrate, and don't
capitalize sentences for you.

The Tette Dot is the key with a white dot, right of the space bar.

| Input | What happens |
| --- | --- |
| Tap a letter, digit or mark | Types it when your finger lifts, or when another finger lands, whichever comes first. Letters stay in order when your thumbs overlap. |
| Slide off a key before lifting | Types nothing, unless the slide is a flick down (§ Flicks). |
| Tap the same key twice quickly | Types it twice. |
| Hold a, e, i, o, u, n, c, s or y | Its accents appear above it. Slide to one and lift to type it. |
| Lift above the accents, or below the held key | Types nothing. |
| Lift without sliding, or past either end of the accents | Types the accent nearest your finger. |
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

### Flicks

Most keys show a small gray character above their own. Flick the key down to type
it. The gray character grows toward the key's center as your finger moves, and it's
ready when it has fully grown, nearly half a key's height down. Lift to type it. A
move that is mostly sideways isn't a flick.

| Input | What happens |
| --- | --- |
| Flick Q to P down | 1 to 0. |
| Flick A to L down | `!` `@` `#` `$` `%` `^` `&` `*` `(`. |
| Flick Z to M down | `)` `~` `` ` `` `€` `£` `§` `…`. |
| Flick comma, period or slash down | What Shift types with it: `<` `>` `?`. |
| Flick a mark on the symbols layer down | What Shift types with it: `_` `+` `{` `}` `\|` `:` `"` `~` `?`. |
| Flick `123` down, or `ABC` on the symbols layer | Esc. |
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
included.

### Delete

| Input | What happens |
| --- | --- |
| Drag left from Delete | Marks the characters before the cursor, one more for each step your finger moves. |
| Slide back toward Delete | Unmarks them, one step at a time. Back at the key, nothing is marked. |
| Lift after a drag | Deletes the marked characters. |
| Flick left from Delete | Deletes the word before the cursor. |
| Drag left from Delete in a terminal | Shows a count on the key, since a terminal can't mark text this way. Lifting deletes that many characters. |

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
