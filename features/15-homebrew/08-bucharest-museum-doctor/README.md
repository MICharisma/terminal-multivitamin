# Homebrew · 08 · Bucharest museum digitization doctor

The National History Museum of Romania's digitization NGO in Bucharest checks the scan-room Mac with `brew doctor` each quarter. The desk saves both output streams for standup and leaves repairs for a separate ticket.

**What it teaches**

- A warning can arrive on standard error with a nonzero exit code.
- `grep -Ei` matches the two kinds of warning in the sample log.
- A clean check, a warning and an unrecognized failure get different reports.

**Lesson steps**

1. Capture the exit code and both output streams for the scan room (`brew doctor`)
2. Pick out warning headings and unexpected library files (`grep -Ei`)
3. Strip the label from each finding and surface unrecognized errors (`${warning#prefix}`)

**Files**

| File | Role |
| --- | --- |
| [`doctor_filter.zsh`](doctor_filter.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |
| [`fixtures/`](fixtures/) | Stub `brew doctor` output |

**Try it**

From the repository root:

```sh
features/15-homebrew/08-bucharest-museum-doctor/doctor_filter.zsh
tests/run-examples.zsh 08-bucharest-museum-doctor
```

The script creates its own folder with `mktemp -d`, works only inside it, and deletes it on exit. It runs the same on macOS and Linux (Homebrew is stubbed from fixtures).
