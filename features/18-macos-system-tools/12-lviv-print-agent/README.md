# macOS system tools · 12 · Lviv print shop launch agent dry-run

A print shop in Lviv drafts a LaunchAgent that would spool a nightly RIP queue. The script lints the plist, shows the `launchctl print` target it would inspect, and never bootstraps — cleanup is a no-op because nothing loaded.

**What it teaches**

- `plutil -create` and `-insert` build the property list one value at a time
- `plutil -extract` reads back the label and `-lint` checks the completed file
- The script prints the proposed `launchctl print` target without loading an agent

**Lesson steps**

1. Create a property list with the print shop’s service label (`plutil -create`)
2. Check the completed property list before inspecting the service (`plutil -lint`)
3. Build the argument array and confirm the label round-trips (`plutil -insert`)
4. Preview the service target without loading an agent (`launchctl print`)

**Files**

| File | Role |
| --- | --- |
| [`spool_agent.zsh`](spool_agent.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/18-macos-system-tools/12-lviv-print-agent/spool_agent.zsh
tests/run-examples.zsh 12-lviv-print-agent
```

The script creates a temporary folder for its files and deletes that folder on exit. It needs macOS; on Linux it prints a message and exits 2, and the test runner skips it.
