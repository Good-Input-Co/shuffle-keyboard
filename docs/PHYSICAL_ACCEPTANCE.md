# Test the keyboard on a touchscreen

Automated tests can't tell whether typing feels right. Go through this list by hand
before a release, on a touchscreen of 10 to 13 inches in a normal Plasma Wayland
session. After installing, use only touch, except where a check asks for a mouse or a
physical keyboard.

## Before you start

1. Install the keyboard and turn it on, as in the README under Install. From a
   checkout that is already set up:

   ```sh
   ./install-keyboard.sh
   ```

2. Sign out and back in. Until you do, you're testing the old copy.
3. Tap a text field. The keys come up, and the bottom panel or dock moves out of the
   way.

If the computer has Shuffle's copy of the keyboard for the sign-in screen, the
installer updates that too and asks for your password once.

**To stop testing at any time,** go to System Settings → Keyboard → Virtual Keyboard,
select **None** and apply. To remove the keyboard after that, run
`./uninstall-keyboard.sh`.

## Recording results

Write `Pass`, `Fail` or `Note: …` for each check. For every failure, name the
application and say exactly what happened. If you keep hitting the wrong key, write
down which key you aimed for and which one you got. Changing the layout takes a full
typing test, as in [FEASIBILITY.md](FEASIBILITY.md) § Row geometry.

## Every input

Go through [INPUT.md](INPUT.md) row by row by touch. Then do it again with a mouse,
wherever a row can take a click. Each row does what it says. Name any that doesn't.

## Typing

| Do | You should see |
| --- | --- |
| Type a sentence quickly in a KDE or Qt application, a GTK application, Firefox, Chromium or an Electron application, and a terminal | No character is lost, doubled, out of order or wrong |
| Type `bookkeeper committee coffee` at normal speed | Every double letter, without slowing down for the second tap |
| Type `the quick brown fox` as fast as you can with both thumbs, letting one land before the other lifts | Every letter, in order |
| Type a paragraph at speed | Every tap on the space bar types one space. It never starts trackpad mode or moves the text cursor |
| Type several sentences at normal speed | Your taps land on the keys you meant. Note any that land to the left or right |
| Switch quickly between Shift, Caps Lock, `123`, the emoji and `ABC`, several times | Each does what `INPUT.md` § Keys says, and nothing is left on |
| In the keyboard's settings, choose Français and apply. Hold `e` and lift. Then do the same with Deutsch and Español | The keys change at once: AZERTY, and `é`; QWERTZ, with `ß` on `s`; `ñ` after `l`. Choose the system's language again afterwards |
| Tap Shift, then comma. Do the same with period and slash | `<`, `>` and `?`. Shift turns off after each |

## Gestures

| Do | You should see |
| --- | --- |
| Flick down each key in the top row, then comma, period, slash and every mark in the symbols' second row | The gray character above the key, and never the key's own character as well |
| Type a sentence fast with two thumbs | No flick happens by accident |
| Hold the space bar, then move left, right, up and down. Do it again by sliding along the space bar. Try a KDE application, a browser and a terminal | The text cursor follows and no space is typed. When you lift, the keys return and the cursor stays |
| In a KDE application and a browser, drag left from Delete across five characters, slide back two and lift | Exactly three characters are deleted |
| Do the same in a terminal | The count shows on the key, and three characters are deleted |
| Flick left from Delete | One word is deleted |
| Hold `e`, slide to `é` and lift | `é` |
| Hold `e`, slide down below the key and lift | Nothing is typed |

## Shift, Ctrl and Alt

| Do | You should see |
| --- | --- |
| In a chat box, tap Shift, then Go | A new line. Nothing is sent |
| In a form, tap Shift, then Tab | The previous field |
| Tap Shift, then slide along the space bar | Text is selected |
| Open a menu and flick `123` down | The menu closes |
| Double-tap Ctrl and tap Z three times | Three steps are undone, and Ctrl stays lit until you tap it again |

## Trackpad mode

| Do | You should see |
| --- | --- |
| Tap the trackpad mark, then click in other applications | The keys dim, stop typing and stay up |
| Tap the mark again | You can type at once, where you last clicked |
| Turn trackpad mode on and tap Hide. Do it again with the tray entry | The keys close and stay closed. The next text field brings them back for typing |
| In a KDE application and a browser: point, click, drag to select text, drag an item, scroll a long page and right-click | Each lands where the pointer is, the first time |
| Turn trackpad mode on for the first time | The pointer moves at once, with no question and no remote-control notice |

If Plasma asks for permission in the last check, note it: the keyboard is using the
portal instead of KWin. Once you allow it, it shouldn't ask again, even after you sign
out and in.

## Opening and closing

| Do | You should see |
| --- | --- |
| Tap several text fields | The keys open every time |
| Close the keys with Hide ten times | They close every time, and a text field brings them back every time |
| On plain Plasma, open and close the keys | The bottom panel slides away and comes back. Nothing overlaps or jumps |
| On Shuffle, open and close the keys | The dock slides down and out, and comes back with a small bounce. It never lands on top of anything or leaves an empty space |

### From the tray entry

| Do | You should see |
| --- | --- |
| With no text field chosen, tap **Keyboard** in the tray, or in Control Center on Shuffle | The keys rise, and Control Center closes. With Kadunce, the window makes room as they rise, not afterwards |
| Sign in and tap the entry before you touch any text field | The keys open the first time |
| Tap into a text box, close the keys, then tap the entry and type | Your typing goes into that box |
| Tap the entry while the keys are up | They slide down |
| On Shuffle, maximize a window with the keys closed | It reaches down to the dock, with no bar on top of the dock |

## Floating keys

| Do | You should see |
| --- | --- |
| Drag the docked keys up by the strip | They come off the edge under your finger. The window behind goes back to full size once, with no second step |
| Compare them docked and lifted | The same keycaps, glass, letters and press. As they rise and close, glass and keys move as one |
| Carry them fast, slowly and in circles | They stay under your finger |
| Type with both thumbs, at full size and small | No missed or wrong keys |
| Put them over a light page, a dark one and a photo | You can read every label |
| Touch just beside them | The touch reaches the application |
| Put them anywhere, even over the line you're typing | They stay there until you carry or close them |
| Close them, then tap a field they would cover | They open beside it |
| Let them go at the bottom edge | They dock, and the dock and the window behave as before |
| Open the keys on a display without touch, for the first time | They float, at their own size from the first frame |
| Open them on a touch display, for the first time | They're docked, and the window makes room |
| Dock or lift them on one display, then open them on the other | The other keeps its own way, also after you unplug a monitor and plug it back in |
| Switch the tablet's own display off, and open them on the monitor | They still float |
| Dock them on a monitor | They're no bigger under a ruler than on the tablet, in the middle of the bottom edge |
| Lock the screen with the keys floating | They float there too, and unlock it |

## Looks

| Check | You should see |
| --- | --- |
| The rows | They match `KEYBOARD-CONTRACT.md` § Layout. No key is cut off or too narrow |
| The letter keys | Square, or all narrowed by the same amount to fit the screen. The spacing is the same in all three rows |
| The middle | The gap between T and Y is at the center of the card |
| The right side | Delete, Go, the slash and Hide end on one edge. Go fills its row and has dark text on a light key |
| The bottom row | Ctrl, Alt, a wide space bar, the white dot, Hide |
| The white dot, tapped | It opens what the Meta key opens. On Shuffle that's Search |
| The symbols and the emoji | The card keeps its shape. Nothing overlaps, is cut off or leaves a gap |
| The strip above the keys | A short line and nothing else |
| A dark Plasma style (on Shuffle, Dark in Shuffle Settings) | The keys are dark |
| A light Plasma style | The card is light with dark labels. You can read every label, the accents, the emoji and the trackpad |
| The sign-in screen, on Shuffle | The keys are dark |
