# HTTP with curl · 07 · Tromsø aurora forecast timing

The Tromsø observatory desk pulls the night's forecast and wants durable
transfer metrics, not wall-clock timing. `curl -w` reports `http_code`, `content_type` and `size_download` separately from the body. The report prints the JSON first, then those three fields.

**What it teaches**

- `curl -o` keeps the forecast in a file while `-w` sends the status, media type and byte count to standard output
- `${(f)summary}` gives each measurement one line

**Lesson steps**

1. Save the forecast and collect three measurements on standard output (`curl -w`)
2. Prefix only the lines that came from the observatory (`sed`)
3. Split the write-out on newlines and print each measurement (`${(f)name}`)

**Files**

| File | Role |
| --- | --- |
| [`serve_static.py`](../serve_static.py) | Local server for the copied files |
| [`aurora_timing.zsh`](aurora_timing.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`fixtures/forecast.json`](fixtures/forecast.json) | Sample aurora forecast payload |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/13-http-with-curl/07-tromso-aurora-timing/aurora_timing.zsh
tests/run-examples.zsh 07-tromso-aurora-timing
```

The script creates its own folder with `mktemp -d`, serves the forecast on
`127.0.0.1`, and deletes the sandbox on exit.
