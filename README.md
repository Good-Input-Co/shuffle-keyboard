<p align="center">
  <img src="assets/readme/banner.webp" alt="Shuffle Keyboard. Black keycaps on glass, floating over an aurora." width="100%">
</p>

Shuffle Keyboard is an on-screen keyboard for KDE Plasma, with large keys and a
trackpad built in. Dock it at the bottom of the screen, or lift it off and let it float
over your windows. Flick a key down for its number or symbol, and slide along the space
bar to move the text cursor.

It's a fork of KDE's [Plasma
Keyboard](https://invent.kde.org/plasma/plasma-keyboard), with a new layout and new
gestures. It installs beside the original and doesn't replace it. KDE doesn't make or
endorse this one.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="docs/INPUT.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

Free and open source, for KDE Plasma 6.7 or newer on Wayland. Designed for touchscreens
of 10 to 13 inches. It also works with a mouse.

## Docked

Tap a text field and the keys rise from the bottom of the screen. Type fast with two
thumbs, and the letters stay in order. In most apps, sentences start with a capital.

<img src="assets/readme/features/docked.webp" alt="The keys docked at the bottom of the screen, under a chat where a message is being typed." width="100%">

| To | Touch |
| --- | --- |
| Open the keys | Tap a text field, or **Keyboard** in the system tray |
| Close them | Tap **Hide**, the key with a small keyboard on it, at the bottom right |
| Type an accent | Hold the letter, slide to the accent, and lift |
| Use a shortcut, such as copy | Tap `Ctrl`, then `C` |
| Lock capitals | Tap `Shift` twice |

## Floating

Drag the keys up by the strip above them, and they float over your windows, which keep
their size.

<img src="assets/readme/features/floating.webp" alt="The full keyboard floating over a chat, with a photo of a red boat behind it." width="100%">

Make the keys small enough, or double-tap the strip, and they change to a phone's layout.

<img src="assets/readme/features/phone.webp" alt="Smaller floating keys in a phone's layout, in an empty part of the same chat." width="100%">

| To | Touch or mouse |
| --- | --- |
| Lift the keys off the edge | Drag them up by the strip |
| Move them | Drag the strip |
| Make them larger or smaller | Drag a corner |
| Change to a phone's layout, or back | Double-tap or double-click the strip |
| Dock them again | Drop them at the bottom edge of the screen |

Each display remembers where you put them.

## Flick for symbols

Flick a key down to type the small gray character above its letter. `Q` to `P` have the
numbers, and the rows below have the symbols you use most. Flick `123` down for `Esc`, or
tap it for more symbols and emoji.

<img src="assets/readme/features/flick.webp" alt="The T key pressed, showing a large 5 in place of the letter." width="100%">

## Move the text cursor and delete

<img src="assets/readme/features/delete.webp" alt="A finger dragged left from Delete. The key says 14, and the last 14 characters of the message are marked." width="100%">

| To | Touch |
| --- | --- |
| Move the text cursor | Slide along the space bar |
| Select text | Tap `Shift`, then slide along the space bar |
| Delete exactly what you want | Drag left from Delete. It counts and marks what goes. Lift to delete it, or slide back |
| Delete a word | Flick left from Delete |

## Trackpad

Tap the mark at the right end of the space bar, and all the keys become a trackpad for
the pointer.

<img src="assets/readme/features/trackpad.webp" alt="The keys dimmed, with the trackpad mark lit at the right end of the space bar." width="100%">

| To | Touch |
| --- | --- |
| Move the pointer | Slide one finger |
| Click | Tap |
| Drag | Hold still, then move |
| Scroll | Slide two fingers |
| Right-click | Tap with two fingers |
| Go back to typing | Tap the mark again |

[docs/INPUT.md](docs/INPUT.md) has every tap, flick and drag.

The pictures show the Shuffle desktop. There, [Kadunce](https://github.com/Good-Input-Co/kadunce)
draws the glass behind the keys, and the window you're typing in makes room for docked
keys. Without Kadunce, the keys sit on a plain dark card.

## With a mouse

On a computer without a touchscreen, click **Keyboard** in the system tray. The keys
float, and stay until you put them away. They have no trackpad there, and never open by
themselves.

## What it doesn't do

- **Every language:** the keys come in English, German, French, Spanish, Portuguese, Italian,
  Dutch and Polish. In any other language they're American QWERTY, and there is no way to
  write Japanese, Chinese or Korean.
- **Typing help:** there is no autocorrect, word suggestions, swipe typing or dictation.
- **Sound or vibration** when you tap a key.

## Before you install

- **You install it again after each Plasma update,** then sign out and back in.
- **The sign-in screen keeps Plasma's own on-screen keyboard.**
- **We test on Arch Linux and CachyOS.**

## Install

These steps are for Arch Linux and CachyOS. The keyboard is built on your computer from
the code on this page, and goes in your home folder. Type the commands into Konsole,
Plasma's terminal.

1. Check your Plasma version. It must say 6.7 or higher.

   ```bash
   plasmashell --version
   ```

2. Update your computer, install what the build needs, and download the keyboard. Type
   your password when asked, and answer `Y`.

   ```bash
   sudo pacman -Syu --needed base-devel git cmake ninja pkgconf extra-cmake-modules qt6-base qt6-declarative qt6-virtualkeyboard qt6-wayland kcoreaddons ki18n kcmutils kconfig kcrash libplasma layer-shell-qt libxkbcommon wayland wayland-protocols plasma-wayland-protocols
   cd ~ && git clone https://github.com/Good-Input-Co/shuffle-keyboard.git
   ```

   If that updated Plasma or the kernel, restart the computer now.

3. Install it. This needs no password. It ends by saying that the Shuffle Keyboard on
   disk is now this build.

   ```bash
   cd ~/shuffle-keyboard && ./install-keyboard.sh
   ```

4. Open **System Settings → Keyboard → Virtual Keyboard**, choose **Shuffle Keyboard**
   and **Apply**. Then sign out and back in.

<details>
<summary>Update or remove it</summary>

To get a newer keyboard, and after each Plasma update, run this, then sign out and back
in:

```bash
cd ~/shuffle-keyboard && git pull && ./install-keyboard.sh
```

To remove it, first choose **None** or Plasma's own keyboard in **System Settings →
Keyboard → Virtual Keyboard**, and **Apply**. Then run this, and sign out and back in:

```bash
cd ~/shuffle-keyboard && ./uninstall-keyboard.sh
```

Your settings stay in `~/.config/shufflekeyboardrc`.

</details>

## For developers

<details>
<summary>Working in this repository</summary>

Start with [AGENTS.md](AGENTS.md), the rules for working here.
[docs/README.md](docs/README.md) lists every other page and every test script. The
main branch is `shuffle-1.0`.

You need Qt 6.10, KDE Frameworks 6.26 and Plasma 6.7 or later. The packages are the
ones under Install. `tests/verify.sh` also needs `clang` and `dbus`.

```sh
cmake -S . -B build -G Ninja -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
tests/verify.sh
```

- The program is `build/bin/shuffle-keyboard`.
- `tests/verify.sh` checks formatting and license headers, then builds and runs the
  tests. Run it before you propose a change.
- KWin must start the program as its virtual keyboard. Started as a normal
  application it exits, unless `SHUFFLE_PREVIEW_MODE=1` is set for an isolated
  test.
- Don't replace the keyboard you're using while you develop. Install into a
  separate folder first: `cmake --install build --prefix "$PWD/stage"`.
- Have a touchscreen? [docs/PHYSICAL_ACCEPTANCE.md](docs/PHYSICAL_ACCEPTANCE.md) is
  the checklist for testing a build on one.

The fork installs under these names, so that it and Plasma's own keyboard never
load each other's parts:

| Part | Name |
| --- | --- |
| Program | `shuffle-keyboard` |
| QML modules | `org.shuffle.keyboard`, `org.shuffle.keyboard.lib` and `QtQuick.VirtualKeyboard.Styles.Shuffle` |
| Settings page | `kcm_shufflekeyboard` |
| Layouts | `share/shuffle-keyboard` |
| Settings | `shufflekeyboardrc`, copied from `plasmakeyboardrc` the first time it runs |

The one shared name is `plasma-keyboard`, the program that the sign-in screen
starts. Shuffle's package and its sign-in installer point that name at this build.

</details>

## Part of Shuffle

Shuffle Keyboard works on its own. In [Shuffle for Plasma](https://shuffleplasma.com), a
desktop for any PC, especially tablets, it is already set up with these:

<p align="center">
<a href="https://github.com/Good-Input-Co/kadunce"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-kadunce-dark.png"><img src="assets/readme/dock-kadunce-light.png" alt="Kadunce" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/tettegouche"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-tettegouche-dark.png"><img src="assets/readme/dock-tettegouche-light.png" alt="Tettegouche" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/temperance"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-temperance-dark.png"><img src="assets/readme/dock-temperance-light.png" alt="Temperance" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/gooseberry"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-gooseberry-dark.png"><img src="assets/readme/dock-gooseberry-light.png" alt="Gooseberry" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/split-rock"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-split-rock-dark.png"><img src="assets/readme/dock-split-rock-light.png" alt="Split Rock" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/shuffle-keyboard"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-shuffle-keyboard-dark.png"><img src="assets/readme/dock-shuffle-keyboard-light.png" alt="Shuffle Keyboard" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/output-browser"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-output-dark.png"><img src="assets/readme/dock-output-light.png" alt="Output Browser" width="112"></picture></a>
</p>

## Help and bugs

Report a bug in this repository's [Issues](../../issues). Say what you did, what
happened, and your Plasma version (`plasmashell --version`).

## License

Shuffle Keyboard is a fork of Plasma Keyboard 6.7.5, by KDE's contributors, and
keeps its licenses. Each file's header names its license, most often version 2 or 3
of the GNU GPL. The pictures of the keyboard on this page have that license too. The
texts are in [LICENSES](LICENSES).

The project names and marks are not covered by those licenses. See
[docs/TRADEMARKS.md](docs/TRADEMARKS.md). KDE, Plasma and Plasma Keyboard are names
of the KDE community, which doesn't make or endorse Shuffle Keyboard.

## Photo credits

The chat in the pictures is made up. The boat photo is by
[Rod M](https://unsplash.com/photos/lRO3FVWoG8s) on Unsplash.

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
