# Searching text with grep · 12 · Colombo tea export desk, grading the catalogue, in portable sh

A tea export desk in Colombo grades lots as BOP, BOPF, FBOP, OP and Dust. Portable `sh` sticks to POSIX grep: `-x` matches a whole grade line, `-F -e` builds an OR of leaf grades, `-v` drops Dust, and `if grep -q` handles a quiet no-match.

**What it teaches**

- `awk` can count backwards from the weight when an estate name contains spaces
- `grep -x` matches the complete grade and `-c` counts those matches
- Several `-e` patterns accept any listed grade. Spaces on both sides keep the grade a complete field.
- `grep -v` leaves out Dust. A status of 1 from `grep -q` means no matches.

**Lesson steps**

1. Read each grade just before the weight, even after a two-word estate (`awk`)
2. Count BOP without counting BOPF or FBOP (`grep -x`)
3. Select three grades for the London buyer (`grep -F -e`)
4. Drop Dust but keep the broken leaf (`grep -v`)
5. Distinguish an absent grade from a search error (`grep -q`)

**Files**

| File | Role |
| --- | --- |
| [`grade_check.sh`](grade_check.sh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/05-searching-text-with-grep/12-colombo-tea-export/grade_check.sh
tests/run-examples.zsh 12-colombo-tea-export
```

The script creates its own folder with `mktemp -d`, works only inside it, and deletes it on exit. It runs the same on macOS and Linux (any POSIX `sh`).
