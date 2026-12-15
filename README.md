<p align="center">
  <img src="assets/readme/hero-screen.jpg" alt="The Shuffle Keyboard typing into the Output Browser start page on the Tablet" width="100%">
</p>

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/name-dark.png"><img src="assets/readme/name-light.png" alt="Shuffle Keyboard" width="526"></picture></h1>

A touch keyboard and precision pointer for KDE Plasma 6 on Wayland. It runs on
any Plasma 6 desktop.

<p>
  <a href="#install"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-install-dark.png"><img src="assets/readme/pill-install-light.png" alt="Install" width="88"></picture></a>
  <a href="#controls"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-controls-dark.png"><img src="assets/readme/pill-controls-light.png" alt="Controls" width="106"></picture></a>
  <a href="docs/README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-docs-dark.png"><img src="assets/readme/pill-docs-light.png" alt="Docs" width="80"></picture></a>
  <a href="https://shuffleplasma.com"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/pill-shuffle-dark.png"><img src="assets/readme/pill-shuffle-light.png" alt="Shuffle for Plasma" width="189"></picture></a>
</p>

For KDE Plasma 6.7 or newer on Wayland, tested on Plasma 6.8.3. Free and open source.

## What you get

<table>
  <tr>
    <td width="50%" valign="top"><b>Big keys</b><br>Four large rows centred on a card at the bottom of the screen.</td>
    <td width="50%" valign="top"><b>Flick keys</b><br>Flick a key for its digit or punctuation mark.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><b>Caret trackpad</b><br>Slide along the space bar to move the text cursor.</td>
    <td width="50%" valign="top"><b>Pointer trackpad</b><br>A latch turns the whole keyboard into a trackpad for the pointer.</td>
  </tr>
</table>

## Controls

<table>
  <tr><th>Task</th><th>Touch</th><th>Keyboard</th></tr>
  <tr><td><b>Shuffle Keyboard</b></td><td>Tap a text field</td><td>—</td></tr>
  <tr><td><b>Precision surface</b></td><td>Tap the trackpad mark at the space bar's right end</td><td>—</td></tr>
</table>

The Keyboard entry in the system tray (or, on Shuffle, in Control Center)
brings the keys up at any time. Tap Hide, at the bottom right, to put them away.
Every input is in [`docs/INPUT.md`](docs/INPUT.md).

- What it is: [`docs/KEYBOARD-CONTRACT.md`](docs/KEYBOARD-CONTRACT.md)
- Why it is built this way: [`docs/FEASIBILITY.md`](docs/FEASIBILITY.md)
- The by-hand pass on a touch device:
  [`docs/PHYSICAL_ACCEPTANCE.md`](docs/PHYSICAL_ACCEPTANCE.md)

## Built on KDE's Plasma Keyboard

It is a fork of KDE's Plasma Keyboard 6.7.5. It keeps Plasma Keyboard's input
delivery, Qt Virtual Keyboard and KWin's input-method path, and adds no input
engine of its own. It carries KDE's licence. The project's own names and marks
are covered separately, in [`docs/TRADEMARKS.md`](docs/TRADEMARKS.md).

## Install

**Quick start** for Arch Linux or CachyOS with Plasma 6 on Wayland, in Konsole:

```bash
sudo pacman -Syu
git clone https://github.com/Good-Input-Co/shuffle-keyboard.git
cd shuffle-keyboard && ./install-keyboard.sh
```

Then choose Shuffle Keyboard in System Settings → Keyboard → Virtual Keyboard, and sign out and back in. Every step, explained, is below.

<details>
<summary>Step by step</summary>

These steps are for Arch Linux or CachyOS running KDE Plasma 6.7 or newer in a
Wayland session, the default on both. The Keyboard is built on your computer
from this page's code, so you type a few commands into **Konsole**, Plasma's
terminal. Open it from the application launcher. It installs in your own home
folder, needs no password, and sits beside Plasma's own keyboard without
replacing it.

### 1. What you need

Check your Plasma version. It must say 6.7 or higher:

```bash
plasmashell --version
```

Bring the computer up to date. If you just did this for another part of the
suite, skip it:

```bash
sudo pacman -Syu
```

Restart the computer only if that update installed a new `kwin`,
`plasma-workspace` or kernel (`linux`, or `linux-cachyos` on CachyOS): the Keyboard is built against what is
installed, so that has to be what is running.

Then install what the build needs. Type your password when asked, and answer
`Y`:

```bash
sudo pacman -S --needed base-devel git cmake ninja pkgconf extra-cmake-modules qt6-base qt6-declarative qt6-virtualkeyboard qt6-wayland kcoreaddons ki18n kcmutils kconfig kcrash libplasma layer-shell-qt libxkbcommon wayland wayland-protocols plasma-wayland-protocols
```

If pacman says a package **is up to date -- skipping**, or **there is nothing
to do**, that is normal: it is already installed.

### 2. Download

This puts the code in a folder called `shuffle-keyboard` in your home folder.
Use `git` rather than GitHub's Download ZIP, so a later update is one command:

```bash
cd ~
git clone https://github.com/Good-Input-Co/shuffle-keyboard.git
cd shuffle-keyboard
```

### 3. Install

```bash
./install-keyboard.sh
```

It counts six steps, `[1/6]` to `[6/6]`. At step
6 it says **no copy under /usr/local; nothing to bring level**; that step is
for Shuffle's sign-in screen and has nothing to do on a plain Plasma desktop.
It ends by saying the Keyboard on disk is now this build.

### 4. Turn it on

1. Open **System Settings → Keyboard → Virtual Keyboard**.
2. Select **Shuffle Keyboard** and choose **Apply**.
3. Sign out and back in, so KWin starts it.

The sign-in screen keeps Plasma's own on-screen keyboard.

### 5. Check it worked

- On a touchscreen, tap a text field. Four rows of large keys come up at the
  bottom of the screen. Tap **Hide**, at the bottom right, to put them away.
- With a mouse, the **Keyboard** entry in the system tray brings the keys up.
- Tap the trackpad mark at the space bar's right end: the keys turn into a
  trackpad for the pointer.

### 6. Update

After every Plasma update, and to get a newer Keyboard:

```bash
cd ~/shuffle-keyboard
git pull
./install-keyboard.sh
```

Then sign out and back in. Until you do, you keep typing on the copy KWin
started.

### 7. Uninstall

1. Open **System Settings → Keyboard → Virtual Keyboard**, select **None**,
   or Plasma's own keyboard, and choose **Apply**. The uninstaller refuses
   while the Shuffle Keyboard is still chosen, so a touch-only computer is
   never left with no keys at the next sign-in.
2. In Konsole:

   ```bash
   cd ~/shuffle-keyboard
   ./uninstall-keyboard.sh
   ```

3. Sign out and back in.

To delete the download too, run `rm -rf ~/shuffle-keyboard`.

</details>

## For developers

On an Arch-family Plasma 6 development system, with Qt 6.10, KDE Frameworks
6.26 and Plasma 6.7 or later, Qt Virtual Keyboard, Qt Wayland and LayerShellQt
(`.github/workflows/arch.yml` lists the Arch packages):

```sh
cmake -S . -B build -G Ninja -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
```

The executable is `build/bin/shuffle-keyboard`. `tests/verify.sh` formats, checks
licence headers, builds and runs the tests.

Do not replace the active desktop keyboard while developing. Install into a
staging prefix first:

```sh
cmake --install build --prefix "$PWD/stage"
```

`./install-keyboard.sh` builds the Keyboard and replaces the copy in your own
prefix. Where the sign-in screen has its own copy under `/usr/local`, put
there by the Shuffle desktop, it updates that too. KWin must start the binary
as its virtual keyboard. Started as a normal application it exits, unless
`SHUFFLE_PREVIEW_MODE=1` is set for an isolated test. The by-hand pass is
[`docs/PHYSICAL_ACCEPTANCE.md`](docs/PHYSICAL_ACCEPTANCE.md).
`./uninstall-keyboard.sh` removes exactly what `./install-keyboard.sh` put in
your prefix.

The fork installs under its own names, so it can sit beside Plasma's own
keyboard and neither loads the other's pieces: the QML modules
`org.shuffle.keyboard` and `QtQuick.VirtualKeyboard.Styles.Shuffle`, the
settings page `kcm_shufflekeyboard`, layouts under `share/shuffle-keyboard` and
settings in `shufflekeyboardrc`, which it fills from `plasmakeyboardrc` the
first time it runs. The one name it shares is the `plasma-keyboard` program the
sign-in screen starts, which Shuffle's packaging and its sign-in installer
point at this build.

## Part of Shuffle

Shuffle Keyboard works on its own. The Shuffle desktop bundles it and adds a dock that steps aside for it.
[Shuffle for Plasma](https://shuffleplasma.com) is a touch-first desktop with
the parts already set up to work together.

<p align="center">
<a href="https://github.com/Good-Input-Co/kadunce"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-kadunce-dark.png"><img src="assets/readme/dock-kadunce-light.png" alt="Kadunce" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/tettegouche"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-tettegouche-dark.png"><img src="assets/readme/dock-tettegouche-light.png" alt="Tettegouche" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/temperance"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-temperance-dark.png"><img src="assets/readme/dock-temperance-light.png" alt="Temperance" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/gooseberry"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-gooseberry-dark.png"><img src="assets/readme/dock-gooseberry-light.png" alt="Gooseberry" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/split-rock"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-split-rock-dark.png"><img src="assets/readme/dock-split-rock-light.png" alt="Split Rock" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/shuffle-keyboard"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-shuffle-keyboard-dark.png"><img src="assets/readme/dock-shuffle-keyboard-light.png" alt="Shuffle Keyboard" width="112"></picture></a> <a href="https://github.com/Good-Input-Co/output-browser"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/dock-output-dark.png"><img src="assets/readme/dock-output-light.png" alt="Output Browser" width="112"></picture></a>
</p>

## Help and bugs

Report a bug in this repository's [Issues](../../issues).

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/good-input-white.png"><img src="assets/readme/good-input-ink.png" alt="Good Input" width="140"></picture><br><i>Good software starts with good input.</i></p>
