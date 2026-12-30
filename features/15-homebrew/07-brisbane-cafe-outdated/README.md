# Homebrew · 07 · Brisbane cafe POS outdated report

Paddo Espresso's back-of-house Mac in Brisbane runs the till sync. Monday opening prints an outdated report from `brew outdated --json` inside an `emulate -L zsh` function — upgrades wait for the quiet Tuesday close.

**What it teaches**

- `brew outdated --json=v2` puts formulae and casks in separate arrays.
- `emulate -L zsh` keeps the function’s shell options local.
- The checklist compares the first installed version with the available version.

**Lesson steps**

1. Keep the report’s error handling local to its function (`emulate -L zsh`)
2. Select the formulae array and leave the kiosk cask off this list (`brew outdated --json=v2`)
3. Print the opening checklist without upgrading the till (`report_outdated`)

**Files**

| File | Role |
| --- | --- |
| [`outdated_report.zsh`](outdated_report.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |
| [`fixtures/`](fixtures/) | Stub `brew` and canned outdated JSON |

**Try it**

From the repository root:

```sh
features/15-homebrew/07-brisbane-cafe-outdated/outdated_report.zsh
tests/run-examples.zsh 07-brisbane-cafe-outdated
```

The script creates its own folder with `mktemp -d`, works only inside it, and deletes it on exit. It runs the same on macOS and Linux (Homebrew is stubbed from fixtures).
