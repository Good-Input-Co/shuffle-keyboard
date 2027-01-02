# Shuffle Keyboard: Claude Code entry point

`AGENTS.md` has the rules for this repository. Read it first.

## Never copy another checkout over this one

Bring the changed files, never the folder. A copied folder brings its hidden `.git`
with it, which replaces this repository's history and its link to GitHub.

If that has happened, don't commit on top of it. Run:

```sh
git remote add origin https://github.com/Good-Input-Co/shuffle-keyboard.git
git fetch --unshallow origin
git reset --soft origin/shuffle-1.0
git add -A
git diff --cached
```

If Git says the repository is already complete, use `git fetch origin` instead of
the second command. Read the whole difference before you commit any of it.
