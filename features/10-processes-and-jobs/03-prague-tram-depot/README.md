# Processes and jobs · 03 · Prague tram depot, reading the night shift's process list

The night dispatcher at a Prague tram depot checks which trams are still looping on the test track. `ps -o` picks the columns, `ps -p` asks about one tram, `kill -STOP` freezes another so its state letter becomes `T`, and the script always filters by its own pid list — never by grepping `ps` output.

**What it teaches**

- `exec -a` names each tram process for the duration of this exercise
- `ps -o` selects columns and `ps -p` restricts the report to one or more known PIDs
- `S` identifies a sleeping job and `T` a stopped one. Wait for the requested state before printing the row.

**Lesson steps**

1. Give each tram a name the dispatcher can recognize in ps (`exec -a`)
2. Wait until each tram is sleeping before taking a reading (`ps -o state=`)
3. Read the state and command, then sort by tram name (`ps -o`)
4. Narrow the list to tram 15 (`ps -p`)
5. Stop tram 22, observe state T and resume the job (`kill -STOP`)
6. Count just the processes started for this shift (`ps -p`)

**Files**

| File | Role |
| --- | --- |
| [`list_processes.zsh`](list_processes.zsh) | The runnable script, with `# region:` markers for the lesson steps |
| [`lesson.json`](lesson.json) | Lesson steps for multivitamin-web: label, command, and highlighted regions |
| [`expected.txt`](expected.txt) | The output the test runner expects (with `LC_ALL=C`) |

**Try it**

From the repository root:

```sh
features/10-processes-and-jobs/03-prague-tram-depot/list_processes.zsh
tests/run-examples.zsh 03-prague-tram-depot
```

The script creates its own folder with `mktemp -d`, works only inside it, and deletes it on exit. It runs the same on macOS and Linux.
