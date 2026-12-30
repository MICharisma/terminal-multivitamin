# macOS desktop bridges · 05 · Kampala school bulletin via AppleScript

Nakasero Primary's office in Kampala assembles the Friday bulletin title from class names. A small function with `emulate -L zsh` calls `osascript -e` to join the list in AppleScript and return one line — no GUI automation, just string work.

**What it teaches**

- `emulate -L zsh` scopes the helper’s shell options.
- `osascript -e` joins the class names passed in argv.
- Each quoted name stays one item in the roster.

**Lesson steps**

1. Localize options inside the bulletin helper (`emulate -L zsh`)
2. Join class names with osascript -e (`osascript -e`)
3. Derive the title and class count from the same roster (`$#array`)

**Files**

| File | Role |
| --- | --- |
| [`bulletin_title.zsh`](bulletin_title.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/17-macos-desktop-bridges/05-kampala-school-bulletin/bulletin_title.zsh
tests/run-examples.zsh 05-kampala-school-bulletin
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
