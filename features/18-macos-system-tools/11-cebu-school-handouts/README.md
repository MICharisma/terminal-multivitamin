# macOS system tools · 11 · Cebu school handout metadata

A science teacher in Cebu checks the science handouts before sharing them over AirDrop. The loop reads each path from an open descriptor and checks its name with `mdls -raw`.

**What it teaches**

- `exec {list}< <(...)` opens a file descriptor for the generated list.
- `mdls -raw` prints the value of a single attribute.
- `exec {list}<&-` closes the descriptor once the list is exhausted.

**Lesson steps**

1. Open the science handout list with process substitution (`process substitution`)
2. Read one complete path at a time from the open descriptor (`IFS= read -r`)
3. Check each raw name against its path and close the descriptor (`mdls -raw`)

**Files**

| File | Role |
| --- | --- |
| [`handout_names.zsh`](handout_names.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/18-macos-system-tools/11-cebu-school-handouts/handout_names.zsh
tests/run-examples.zsh 11-cebu-school-handouts
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
