# Working on Shuffle Keyboard

The rules for anyone who changes this repository, person or assistant.

Shuffle Keyboard is a fork of KDE's `plasma-keyboard`, currently at its 6.7.5
release. The fork adds the layout, gestures, height and look, and the way the
desktop's panels make room for the keys. It has no input engine: Qt Virtual
Keyboard and KWin handle and deliver what you type. The main branch is
`shuffle-1.0`.

## Before you start

1. For every task, read this page and these three:
   - `docs/KEYBOARD-CONTRACT.md`: what the keyboard does and how it works
   - `docs/INPUT.md`: every tap, flick and drag
   - `docs/FEASIBILITY.md`: why it's built on Plasma Keyboard
2. For anything a person sees, read the shared visual language first:
   [Itasca](https://github.com/Good-Input-Co/kadunce/blob/main/docs/ITASCA-VISUAL-LANGUAGE.md),
   in the Kadunce repository.

If you have the private Shuffle checkout beside this one, the order of work is on
the board linked from `../shuffle/AGENTS.md`.

## Rules for every Good Input repository

- Get the maintainer's agreement on behavior and looks before you build. Open an
  issue with your evidence, limits and alternatives. For anything people see,
  include a picture. Don't build a proposal that hasn't been agreed.
- Change only what was asked for. Report anything else you find.
- If these pages don't answer a question, ask the maintainer. Don't guess.
- One person or assistant changes the code in a repository at a time. Anyone
  else only reviews, or works on different files.
- Reproduce a bug before you fix it, and measure what causes it.
- Never depend on Shuffle's private features. The keyboard must work on any KDE
  Plasma desktop. Anything that Kadunce or Shuffle adds turns on only when
  they're present, and the keyboard looks for them while it runs.

## Working in a fork

- Keep the fork small enough to rebase onto a later Plasma Keyboard. Change KDE's
  files only where Shuffle's behavior needs it, never to restyle them.
- `upstream` is KDE's repository. A fresh clone doesn't have it, so add it:

  ```sh
  git remote add upstream https://invent.kde.org/plasma/plasma-keyboard.git
  ```

- Every file this fork adds carries an SPDX header that names its license. A file
  without one can't ship. `tests/verify.sh` checks the C++ and QML files in `src/`
  and the C++ files in `autotests/`; check any other file yourself.
- Keep this repository public. Its licenses entitle anyone who receives a build to
  the source.
- Don't change the key sizes or the row offsets in `docs/KEYBOARD-CONTRACT.md`
  without new test results. `docs/FEASIBILITY.md` § Row geometry has the present
  ones.

## Testing

- Run `tests/verify.sh` before you call a change finished. It checks formatting and
  license headers, builds the keyboard and runs the tests. The packages you need
  are in the README.
- The mock compositor test is built only where Qt WaylandCompositor is installed.
  If it's missing, that test was skipped. It didn't pass.
- Configuring with `cmake` adds a commit hook that refuses C++ that isn't
  formatted. `git clang-format` fixes it.
- Automated tests can't judge typing accuracy, delay, lost characters, focus or
  comfort. Check those by hand on a touchscreen, with
  `docs/PHYSICAL_ACCEPTANCE.md`.
- Nothing merges until the maintainer has accepted it on their own PC, even when
  every test passes. If it can't be seen there, say so, say how you tried it, and
  wait for a yes.

## Installing on someone's computer

- An assistant working on the maintainer's tablet, with their permission, installs
  the build and runs `kbuildsycoca6` without asking again.
- Never restart Plasma or sign them out without asking. Both close their open work.
- Otherwise, give the maintainer the exact commands from the README's Install
  section.

## Writing

- `docs/INPUT.md` lists every input the keyboard handles. Other pages link to it.
  The README may repeat rows of its first table, and they must match.
- Each page covers one subject and says what is true now. History stays in Git.

## Git history

- Commits carry no AI assistant as author or committer, and no credit lines for
  one. The `Commit credit` check enforces it.
- Changes arrive as commits, never as a folder copied from somewhere else.
- Work freely on your own branch, and commit as you go.
- Before you open or merge a pull request, clean up the branch. Its history
  should show product or engineering changes, not your debugging.
- Keep commits that stand for separate behavior, architecture, migration or
  design decisions. Squash failed attempts, test repairs, typo fixes, CI retries
  and forgotten files into the commit they belong to.
- Aim for one to three meaningful commits per pull request. Don't combine
  unrelated changes to get there.
- Clean up the branch before anyone installs or tests it, so that what they test
  is what gets merged. Don't rewrite it after that.
- Never rewrite history that is already on `shuffle-1.0`.
