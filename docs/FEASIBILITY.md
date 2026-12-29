# Why the keyboard is built this way

Why we forked Plasma Keyboard, how we tested that no key is lost, how we chose the
key spacing, and which KWin and Qt behavior we rely on.

## The path from a key to an application

1. You touch a key. The keyboard's QML calls
   `QVirtualKeyboardInputEngine::virtualKeyClick`.
2. Qt Virtual Keyboard produces the text or key event.
3. Plasma Keyboard's client for the `input-method-v1` protocol passes it to KWin.
4. KWin delivers it through the text-input protocol the application supports. If the
   application has none, KWin sends key events.

A key with Ctrl or Alt skips steps 1 and 2. So does Shift with Go, Tab, the space
bar, Esc, Delete or an arrow. The client sends KWin a key press with its modifiers.

We use Qt Virtual Keyboard only as an input engine. Its panel is one invisible pixel,
and the keys on screen are drawn by this fork. KWin handles application compatibility
and the active keymap.

## What we chose from

| Option | Verdict | Why |
| --- | --- | --- |
| Plasma Keyboard with KWin | Chosen | It's Plasma's own way to type into any application, and it already works with Qt, GTK, browsers and applications without text-input support |
| Qt Virtual Keyboard alone | No | A good input engine, but each Qt application loads its own copy, so it can't type into the others |
| Fcitx5 | No | Good for typing in many languages, but it has no touch layout or trackpad. It would add a layer between the keys and KWin and deliver nothing better on Plasma, the only desktop we support |
| Sending made-up input to each application | No | Less reliable on Wayland, and it repeats what KWin already does |

The trackpad moves the pointer through KWin's fake-input protocol, or the desktop's
RemoteDesktop portal if KWin doesn't offer it
([KEYBOARD-CONTRACT.md](KEYBOARD-CONTRACT.md) § Trackpad mode). The keyboard only
recognizes the gestures. KWin or the portal moves the pointer.

## Delivery tests

We sent text with 1 ms between keys, in a separate virtual KWin session, and compared
the result byte for byte.

| Application | Result |
| --- | --- |
| Qt and KDE text field | All 1,080 characters correct |
| GTK 4 text field | All 1,080 characters correct |
| Firefox, native Wayland | All 1,080 characters correct |
| Chromium, native Wayland | All 1,080 characters correct |
| Electron 42, native Wayland | All 1,080 characters correct |
| Konsole | A line and Enter, correct |

We repeated the test in Qt and GTK with this keyboard's own layout and 1,032
characters of mixed case, numbers and punctuation. Nothing was lost, doubled, out of
order or wrong.

For shortcuts, we typed `abc`, then Select All, Copy, Cut, Paste, Undo and Redo, then
`DONE`. Qt, GTK and Chromium each ended with exactly `abcDONE`.

## Row geometry

[KEYBOARD-CONTRACT.md](KEYBOARD-CONTRACT.md) § Layout gives the key spacing and how
far each row is offset. Two tests on a tablet chose them.

**Spacing and offsets.** We compared our first layout with an ordinary four-row iPad
layout that sent its keys the same way. The iPad layout had almost no missed keys, so
the misses came from the layout and not from delivery. We took its spacing and its
offsets: the home row starts a quarter unit right of the top row, and the bottom row
another half unit.

**Width.** We tried a wider layout, 16 units across, with punctuation to the right of
the letters. Two thumbs typed the same kind of sentence on each layout in turn, and we
compared every touch with the key it was meant for.

| Layout | Wrong keys, all touches | Wrong keys, right thumb |
| --- | --- | --- |
| 12.5 units (in use) | 2.6% | 1% |
| 16 units | 6.4% | 9% |

The punctuation pushed the letters away from where the right thumb lands, even after
we moved the block to suit the thumbs. The 12.5-unit layout has its middle at the
card's center, so punctuation is on flicks and the symbols layer.

## What KWin does that it does not promise

We rely on some things that KWin and Qt do today but don't guarantee. A minor release
of either could change them. The tests named here run against a real KWin.
[README.md](README.md) says when the tests run.

| What we rely on | What breaks if it changes | Tested by |
| --- | --- | --- |
| KWin places the keyboard again only when its input region changes. After a dock gives up its space, we make the region one pixel shorter for one frame (`InputPanelWindow::refreshInteractiveRegion`) | The keys stay a dock's height above the bottom of the screen | `tests/verify-seat.sh` |
| KWin measures a finger's place from the corner of the surface under it. If that surface takes no touch, it uses the panel's corner. So floating keys empty their touch area while you carry them (`KeysSurface`) | Floating keys jump or lag while you carry them | Not yet. It needs a touchscreen |
| Qt sends a child surface's last place with each new size, and draws that size a frame or more later. So `KeysSurface` waits for the panel (`wl_subsurface.set_sync`) until the new size is drawn, then sends the place with it. While you drag a corner, the surface already covers all the room the keys can grow into | Floating keys jump as you resize them, or once at the end | Not yet. It needs a touchscreen |
| Qt's private `QWaylandDisplay` lets us take the keys' window out of its focus and put it back (`InputPanelWindow::reclaimFocus`) | Keys opened from the tray entry type nothing | `tests/verify-raise.sh` |
| Straight after signing in, KWin shows the keys only when a field asks. A field on a one-pixel overlay window counts (`ColdStartHold.qml`) | Tapping the tray entry right after signing in shows no keys | `tests/verify-raise.sh` |
| Qt's private `QWaylandSurface::screensChanged` signal tells us when the keys touch a second display (`InputPanelWindow::followSurface`) | The keys may keep the wrong width after displays change | No test of its own |
| KWin's `willShowOnActive` and `forceActivate` calls let us repeat a request that KWin 6.8.1 dropped (`src/keysrequest.h`) | Tapping some text fields shows no keys | No test of its own |

If the focus or the start after signing in stops working, the keyboard logs a line
that starts with `KWin dependency:`. It can't see where KWin placed the keys, so only
`tests/verify-seat.sh` catches the first one.

The lasting fix is in KWin and Qt. KWin would need a way for a keyboard to be placed
again and to show without a text field. Qt would need public versions of the private
calls.
