# Documentation index

Paths are from the repository root.

**Using it**

| Path | What it is for |
| --- | --- |
| `README.md` | What Shuffle Keyboard is, and how to install it |
| `docs/INPUT.md` | Every tap, flick and drag, and what each one does |

**Understanding it**

| Path | What it is for |
| --- | --- |
| `docs/KEYBOARD-CONTRACT.md` | How the keyboard works: look, layout, size, when it opens and closes, and how it works with KWin, Kadunce and the dock |
| `docs/FEASIBILITY.md` | Why we forked Plasma Keyboard, how we tested typing and the layout, and the KWin behavior we rely on |

**Working on it**

| Path | What it is for |
| --- | --- |
| `AGENTS.md` | The rules for contributors |
| `CLAUDE.md` | What Claude Code reads first, and how to recover a copied-over checkout |
| `docs/PHYSICAL_ACCEPTANCE.md` | The checklist for testing on a touchscreen |

**Legal**

| Path | What it is for |
| --- | --- |
| `LICENSES/` | The texts of the licenses that each file's header names |
| `docs/TRADEMARKS.md` | What the licenses don't cover: the names and marks |

## Installing scripts

| Path | What it does |
| --- | --- |
| `install-keyboard.sh` | Builds the keyboard and installs it in your home folder. Details below |
| `uninstall-keyboard.sh` | Removes the files that `install-keyboard.sh` listed. It stops while Plasma is still set to start the Shuffle Keyboard. The settings stay in `~/.config/shufflekeyboardrc` |

`install-keyboard.sh`:

- lists every file it installs, and removes files that an earlier build installed
  and this one doesn't
- stops with an error if the installed program differs from the one it built, or if
  the QML modules aren't where Qt looks for them
- updates the sign-in screen's copy under `/usr/local`, if there is one, with
  `install-signin-keyboard.sh` from the Shuffle repository. That step asks for your
  password. Shuffle's `uninstall-signin-keyboard.sh` removes that copy
- restarts nothing. KWin keeps the copy it started until you sign out

Three environment variables change what the two scripts do:

| Variable | Effect |
| --- | --- |
| `SHUFFLE_KEYBOARD_PREFIX` | Installs to, or removes from, a folder other than `~/.local` |
| `SHUFFLE_DIR` | Says where the Shuffle checkout is, if it isn't beside this one |
| `SHUFFLE_KEYBOARD_UNINSTALL_ANYWAY=1` | Uninstalls even while Plasma is set to start this keyboard |

## Test scripts

Run `tests/verify.sh` for every change. It checks formatting and license headers,
builds the keyboard and runs the tests.

The other scripts start KWin in a private session, with this keyboard as its input
method. They don't touch the session you're using.

| Path | What it checks |
| --- | --- |
| `tests/verify-raise.sh` | The tray entry opens and closes the keys, and typing goes to the right place, both with a text box ready and straight after signing in |
| `tests/verify-seat.sh` | The keys reach the bottom of the screen after a dock gives up its space |
| `tests/verify-panels.sh` | Plasma's bottom panel hides while the keys are up and gets its own setting back, even if the keyboard is killed |
| `tests/verify-caret.sh` | Equal slides left and right move the text cursor equally far |
| `tests/verify-latch.sh` | Hide and the tray entry close the keys in trackpad mode, by mouse and by finger, and the keys stay closed |
| `tests/verify-feedback.sh` | A pressed key, a growing flick and a held key's accents all show |
| `tests/verify-hold.sh` | Holding a key on a physical keyboard types only that key and opens nothing |
| `tests/verify-exit.sh` | When the session ends with the keys up, the keyboard gives back the bottom of the screen and KWin is gone within five seconds |
| `tests/verify-orphan.sh` | If KWin crashes, the keyboard exits with it and doesn't connect to the next one |

- They need `kwin`, `python-gobject`, `dbus` and `mesa` as well as the build
  packages.
- Set `SHUFFLE_KEYBOARD_BUILD` to a build folder to use that build. Otherwise each
  script makes one.
- The caret, feedback, hold and latch scripts report a skip (exit code 77) if
  `fake-input.xml` or `wayland-scanner` is missing. A skip isn't a pass. The other
  five have no skip, so a missing tool makes them fail.

## What runs automatically

| When | What runs |
| --- | --- |
| Every push and pull request that changes more than Markdown files | `tests/verify.sh` on current Arch Linux, and every other test script on Arch as it was on 14 October 2026, with KWin 6.7.5 |
| Every night, and on pushes that change the source or tests | A build, the tests and every other test script on the next Plasma, from Arch's `kde-unstable` |

The nightly run catches changes in the next KWin before it's released. If that KWin
can't draw on the test computer, the run reports those scripts as skipped.
