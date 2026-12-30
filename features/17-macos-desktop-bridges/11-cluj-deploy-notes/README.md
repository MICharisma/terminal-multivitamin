# macOS desktop bridges · 11 · Cluj-Napoca deploy notes on the pasteboard

A small platform co-op in Cluj-Napoca pastes release notes into Slack from Terminal. The release function streams the summary directly into `pbcopy`. Running this script directly replaces the system clipboard.

**What it teaches**

- `print -l` writes one service name per line
- `pbcopy < <(release_notes)` reads the summary without a temporary notes file
- `pbpaste` displays what the next paste will contain

**Lesson steps**

1. Write one service per line between the release and migration notes (`print -l`)
2. Feed the release notes to the clipboard through process substitution (`pbcopy`)
3. Read the summary back before pasting it into Slack (`pbpaste`)

**Files**

| File | Role |
| --- | --- |
| [`deploy_notes.zsh`](deploy_notes.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/17-macos-desktop-bridges/11-cluj-deploy-notes/deploy_notes.zsh
tests/run-examples.zsh 11-cluj-deploy-notes
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
