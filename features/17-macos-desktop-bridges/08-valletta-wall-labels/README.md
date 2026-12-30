# macOS desktop bridges · 08 · Valletta maritime museum wall-label captures

Heritage Malta's maritime museum in Valletta stages wall labels before a gallery opens. A capture plan lists window flags; the script builds `screencapture` argv and, under the headless guard, only prints what would run — no screen-recording prompt on CI.

**What it teaches**

- An array keeps each label next to its output path.
- The plan builds a quiet capture command with `-x` and omits window shadows with `-o`.
- Both terminal modes print the plan. Neither mode takes a screenshot.

**Lesson steps**

1. Record the gallery and destination together for each wall label (`array`)
2. Split each entry and assemble the capture arguments (`screencapture`)
3. Render the actual command array as a dry run (`headless guard`)

**Files**

| File | Role |
| --- | --- |
| [`label_captures.zsh`](label_captures.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/17-macos-desktop-bridges/08-valletta-wall-labels/label_captures.zsh
tests/run-examples.zsh 08-valletta-wall-labels
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
