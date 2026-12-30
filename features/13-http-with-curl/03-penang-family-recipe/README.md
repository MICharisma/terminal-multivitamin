# HTTP with curl · 03 · Penang family laksa recipe

Auntie Mei keeps the family's Nyonya laksa card on a tiny kitchen board. Before
she posts it, `curl -fsSL` fails loud on the missing path; after it lands, the
same flags stream the recipe to stdout.

**What it teaches**

- `curl -fsSL` fails loud on HTTP errors (`-f`), stays silent (`-s`), shows curl errors (`-S`), and follows redirects (`-L`)

**Lesson steps**

1. Place just the laksa card on the kitchen board (`cp`)
2. Distinguish a missing recipe from a failed connection (`curl -fsSL`)
3. Stream the available recipe one ingredient at a time (`while read`)

**Files**

| File | Role |
| --- | --- |
| [`serve_static.py`](../serve_static.py) | Local server for the copied files |
| [`family_recipe.zsh`](family_recipe.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`fixtures/laksa-nyonya.txt`](fixtures/laksa-nyonya.txt) | The family recipe text |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/13-http-with-curl/03-penang-family-recipe/family_recipe.zsh
tests/run-examples.zsh 03-penang-family-recipe
```

The script creates its own folder with `mktemp -d`, serves the recipe on
`127.0.0.1`, and deletes the sandbox on exit.
