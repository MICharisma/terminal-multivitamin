# HTTP with curl · 02 · Antananarivo course material headers

At the University of Antananarivo oral-history desk, the clerk checks whether a
course file is JSON or plain text before opening it. `curl -I` prints the status
line; `curl -sI` feeds Content-Type into a `case` router.

**What it teaches**

- `curl -I` asks for headers only (HEAD), without downloading the body
- `curl -sI` does the same quietly so you can branch on Content-Type

**Lesson steps**

1. Stage a syllabus and a reading list with different media types (`cp`)
2. Check both status lines without downloading either book list (`curl -I`)
3. Use Content-Type to send each file to the right reader (`curl -sI`)

**Files**

| File | Role |
| --- | --- |
| [`serve_static.py`](../serve_static.py) | Local server for the copied files |
| [`course_headers.zsh`](course_headers.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`fixtures/syllabus.json`](fixtures/syllabus.json) | JSON course summary |
| [`fixtures/reading-list.txt`](fixtures/reading-list.txt) | Plain-text reading list |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/13-http-with-curl/02-antananarivo-course-headers/course_headers.zsh
tests/run-examples.zsh 02-antananarivo-course-headers
```

The script creates its own folder with `mktemp -d`, serves both files on
`127.0.0.1`, and deletes the sandbox on exit. Only status lines and Content-Type
values are printed — never the ephemeral port.
