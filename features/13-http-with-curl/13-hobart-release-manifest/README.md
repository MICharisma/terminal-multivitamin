# HTTP with curl · 13 · Hobart release manifest

The Southern Lights release desk in Hobart pulls a manifest for each cut. The local file server accepts the sample headers without authenticating them.
The function saves the JSON body with `-o` and returns only the HTTP status through `-w`. The desk then uses `jq -r` to print every active channel.

**What it teaches**

- combine `curl -fsSL`, `curl -H`, `curl -w`, and `jq` on one release pull

**Lesson steps**

1. Keep the sample bearer value and the requested media type in separate headers (`curl -H`)
2. Write the manifest to a file and fail if the request is refused (`curl -fsSL`)
3. Capture only the HTTP status in the shell variable (`curl -w`)
4. List the name and version of each active channel (`jq -r`)

**Files**

| File | Role |
| --- | --- |
| [`serve_static.py`](../serve_static.py) | Local server for the copied files |
| [`release_manifest.zsh`](release_manifest.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`fixtures/manifest.json`](fixtures/manifest.json) | Sample multi-channel release manifest |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/13-http-with-curl/13-hobart-release-manifest/release_manifest.zsh
tests/run-examples.zsh 13-hobart-release-manifest
```

The script creates its own folder with `mktemp -d`, serves the manifest on
`127.0.0.1`, and deletes the sandbox on exit.
