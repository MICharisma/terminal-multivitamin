# macOS system tools · 08 · Lhasa archive catalog queries

A manuscript archive in Lhasa keeps Spotlight query strings for recurring catalog searches. An associative array maps shelf names to `mdfind` queries; the script prints each query and runs it, reporting only whether the tool exited zero (Spotlight may return no hits in a fresh sandbox).

**What it teaches**

- An associative array pairs each shelf with a query.
- `mdfind -onlyin` limits the search to the example’s temporary archive.
- Spotlight may skip temporary files. Check the query status independently of its hit count.

**Lesson steps**

1. Choose a text query for woodblocks and a filename query for thangkas (`typeset -A`)
2. Copy each query with its shelf key (`${(kv)array}`)
3. Run both searches inside the sample archive only (`mdfind`)

**Files**

| File | Role |
| --- | --- |
| [`catalog_queries.zsh`](catalog_queries.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/18-macos-system-tools/08-lhasa-archive-catalog/catalog_queries.zsh
tests/run-examples.zsh 08-lhasa-archive-catalog
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
