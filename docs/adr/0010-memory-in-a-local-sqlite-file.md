---
status: accepted
---

# What IRIS keeps across Conversations is in one local SQLite file

Until now nothing outlived a command. From `05-memory-a` on, memories, the profile and the notes, reminders, contacts and sent messages stay in one SQLite file on the person's computer, opened with the standard library: any SQLite client can read it, which the course asks for, and nothing new is installed. The file is `data/iris.sqlite3` in the project unless `IRIS_DB` says otherwise; it is git-ignored and created readable by its owner only, because it holds personal data in clear.

Every row has an owner. The code that starts a command chooses the owner (`IRIS_USER`, `local` by default) and hands the harness a view bound to it: no Tool has a parameter for the owner, so the model can neither name nor reach another person's data.

`iris.chat`, `iris.web` and `iris.agent_hello` keep; the demos, the tests and `iris.tools_hello` stay in memory and deterministic.

## Considered Options

- **JSON files, one per kind**: readable too, but writes by two commands at once, and an ordering with a limit, would be ours to write.
- **A file in the user's data folder** (`~/.local/share/iris`): survives moving the project, but it is harder to find for the exercises and differs by system. `IRIS_DB` allows it.

## Consequences

- Encryption at rest, deleting a memory and defending it from hostile content are not here: the last two wait for `11-security`.
- A failure to write is an error the person sees, never a save reported as done.
