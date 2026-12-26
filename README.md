<p align="center">
  <img src="assets/readme/hero-1226.jpg" alt="The keyboard at the bottom of a tablet, after typing &quot;yes please, sunday at seven&quot; into a web page" width="100%">
</p>

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/name-dark.png"><img src="assets/readme/name-light.png" alt="Shuffle Keyboard" width="526"></picture></h1>

A touch keyboard for KDE Plasma, with large keys and a trackpad built in. Flick a
key down for its number or symbol, slide along the space bar to move the text
cursor, or turn all the keys into a trackpad for the pointer.

It's a fork of KDE's [Plasma Keyboard](https://invent.kde.org/plasma/plasma-keyboard),
with a new layout and new gestures. It installs beside the original and doesn't
replace it. KDE doesn't make or endorse this one.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="#controls"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

Free and open source, for KDE Plasma 6.7 or newer on Wayland. Tested on every
Plasma release since 6.7. Made for touchscreens of 10 to 13 inches. Works on its
own; part of Shuffle for Plasma.

## What you get

<table>
  <tr>
    <td width="50%" valign="top"><img src="assets/readme/features/big-keys-1226.jpg" alt="All four rows of keys below a web page, with the text cursor waiting in a reply box"><br><b>Big keys</b><br>Four rows of large keys, centered at the bottom of the screen. Type fast with two thumbs and the letters stay in order.</td>
    <td width="50%" valign="top"><img src="assets/readme/features/flick-keys-1226.jpg" alt="The left side of the keyboard close up, each key with a small gray digit or mark above its letter"><br><b>Flick keys</b><br>Flick a key down to type the small gray digit or mark above its letter.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>Move the text cursor</b><br>Slide along the space bar to put the cursor where you want it. Tap Shift first to select text.</td>
    <td width="50%" valign="top"><b>Trackpad mode</b><br>Tap the mark at the space bar's right end and the keys become a trackpad. Point, click, drag, scroll and right-click.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>Quick delete</b><br>Drag left from Delete to mark what goes, then lift. Flick left to delete a word.</td>
    <td width="50%" valign="top"><b>Shortcuts</b><br>Ctrl, Alt, Tab and Esc are on the keys, so you can copy, paste and undo without a physical keyboard.</td>
  </tr>
</table>

The pictures show the Shuffle desktop, which makes the window shorter so that it
fits above the keys.

### What it doesn't do

- **Other languages:** the keys are always English QWERTY. System Settings has an
  On-Screen Keyboard page that lists many languages, but choosing one doesn't
  change the keys. Hold a letter such as `e` for its accents.
- **Typing help:** there is no autocorrect, word suggestions, swipe typing or
  dictation, and it doesn't capitalize sentences for you.
- **Sound or vibration** when you tap a key.
- **Emoji search:** you choose emoji from a list.

## Controls

<table>
  <tr><th>Task</th><th>Touch</th><th>Keyboard</th></tr>
  <tr><td><b>Shuffle Keyboard</b></td><td>Tap a text field</td><td>—</td></tr>
  <tr><td><b>Precision surface</b></td><td>Tap the trackpad mark at the space bar's right end</td><td>—</td></tr>
</table>

"Precision surface" is trackpad mode. Its mark is the small outlined rectangle on
the space bar.

- **Leave trackpad mode:** tap the mark again.
- **Close the keys:** tap Hide, the key with a small keyboard on it, at the bottom
  right.
- **Open the keys any time:** tap **Keyboard** in the system tray. On Shuffle it's
  also in Control Center.
- **The key with a white dot** does what the Meta key does. On most Plasma
  desktops that opens the application launcher.

Every tap, flick and drag is in [docs/INPUT.md](docs/INPUT.md).

## Install

**Quick start** for Arch Linux or CachyOS with Plasma 6.7 or newer. There are no
packages for other distributions yet. Paste this into Konsole, Plasma's terminal:

```bash
sudo pacman -Syu --needed base-devel git cmake ninja pkgconf extra-cmake-modules qt6-base qt6-declarative qt6-virtualkeyboard qt6-wayland kcoreaddons ki18n kcmutils kconfig kcrash libplasma layer-shell-qt libxkbcommon wayland wayland-protocols plasma-wayland-protocols
git clone https://github.com/Good-Input-Co/shuffle-keyboard.git
cd shuffle-keyboard && ./install-keyboard.sh
```

It asks for your password to install the build tools, then builds the keyboard and
installs it in your home folder. If the first line updated Plasma or the kernel,
restart the computer. Then:

1. Choose **Shuffle Keyboard** in System Settings → Keyboard → Virtual Keyboard,
   and apply.
2. Sign out and back in.

Run the installer again after each Plasma update.

<details>
<summary>Step by step</summary>

The keyboard is built on your computer from the code on this page, so you type a
few commands into **Konsole**, Plasma's terminal. Open it from the application
launcher.

### 1. What you need

Check your Plasma version. It must say 6.7 or higher:

```bash
plasmashell --version
```

Bring the computer up to date. If you just did this for another Good Input app,
skip it:

```bash
sudo pacman -Syu
```

Restart if that updated `kwin`, `plasma-workspace` or the kernel (`linux`, or
`linux-cachyos` on CachyOS). The keyboard is built for the versions you have
installed, so those need to be the ones that are running.

Then install what the build needs. Type your password when asked, and answer
`Y`:

```bash
sudo pacman -S --needed base-devel git cmake ninja pkgconf extra-cmake-modules qt6-base qt6-declarative qt6-virtualkeyboard qt6-wayland kcoreaddons ki18n kcmutils kconfig kcrash libplasma layer-shell-qt libxkbcommon wayland wayland-protocols plasma-wayland-protocols
```

If pacman says a package **is up to date -- skipping**, or **there is nothing
to do**, that is normal: it is already installed.

### 2. Download

This puts the code in a folder called `shuffle-keyboard` in your home folder. Use
`git`, not GitHub's Download ZIP, so that a later update is one command.

```bash
cd ~
git clone https://github.com/Good-Input-Co/shuffle-keyboard.git
cd shuffle-keyboard
```

### 3. Install

```bash
./install-keyboard.sh
```

The installer needs no password, because it installs in your home folder. It
counts six steps, `[1/6]` to `[6/6]`. At step 6 it says **no copy under
/usr/local; nothing to bring level**. That step is for Shuffle's sign-in screen
and has nothing to do on a plain Plasma desktop. The installer ends by saying the
Shuffle Keyboard on disk is now this build.

### 4. Turn it on

1. Open **System Settings → Keyboard → Virtual Keyboard**.
2. Select **Shuffle Keyboard** and choose **Apply**.
3. Sign out and back in, so that Plasma starts it.

The sign-in screen keeps Plasma's own on-screen keyboard.

### 5. Check it worked

- On a touchscreen, tap a text field. Four rows of large keys come up at the
  bottom of the screen. Tap **Hide**, at the bottom right, to close them.
- With a mouse, click **Keyboard** in the system tray to bring up the keys.
- Tap the mark at the space bar's right end. The keys turn into a trackpad for the
  pointer.

### 6. Update

Do this after every Plasma update, and to get a newer keyboard:

```bash
cd ~/shuffle-keyboard
git pull
./install-keyboard.sh
```

Then sign out and back in. Until you do, you keep typing on the old copy.

### 7. Uninstall

1. Open **System Settings → Keyboard → Virtual Keyboard**. Select **None**, or
   Plasma's own keyboard, and choose **Apply**. The uninstaller stops while the
   Shuffle Keyboard is still chosen, so that a computer with only a touchscreen
   isn't left without keys at the next sign-in.
2. In Konsole:

   ```bash
   cd ~/shuffle-keyboard
   ./uninstall-keyboard.sh
   ```

3. Sign out and back in.

Your settings stay in `~/.config/shufflekeyboardrc`. To delete the download too,
run `rm -rf ~/shuffle-keyboard`.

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

Shuffle Keyboard works on any Plasma desktop. More happens when these are
installed:

- **[Kadunce](https://github.com/Good-Input-Co/kadunce)**, windows as cards: the
  window you're typing in makes room as the keys rise.
- **[Shuffle for Plasma](https://shuffleplasma.com)**, a desktop for any PC,
  especially tablets, with all the parts set up to work together. Its dock slides
  away while the keys are up.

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

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
