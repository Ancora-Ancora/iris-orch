# Proposal

## Why

IRIS forgets everything when a command ends: the person repeats where they live, what they eat, what was decided. This slice gives it a selective memory that outlives the program. Source: `materiali/L12-materiali/spec-05_memory.md`, R1 to R10 but for the checkpoint of a Conversation (R2 in part, AC8, the checkpoint part of AC7), which is slice `05-memory-b`.

## What Changes

- Memories, written by `remember` and found by `recall`, which stops being a placeholder; a Profile, written by `update_profile` and present in every request.
- One SQLite file, `IRIS_DB`, each row with its Owner, `IRIS_USER` (ADR-0010).
- Notes, reminders, contacts and sent messages kept across programs in `iris.chat`, `iris.web` and `iris.agent_hello`.
- In the page: the view `Memoria`; `Archivio` and `Posta in uscita` list also what came before this Conversation.
- `/memory` in the chat, `python -m iris.demo_memoria`, and `SOUL.md` says what to remember.

## Capabilities

### New Capabilities
- `memory`: Memories, Profile, Owners and the file that keeps them

### Modified Capabilities
- `tools`: `recall` reads the memory; `remember` and `update_profile`
- `context`: the Profile in every request
- `mock-store`: a kept store beside the one in memory
- `configuration`: `IRIS_DB`, `IRIS_USER`
- `identity`: what to remember, what IRIS cannot see
- `cli`: commands that keep, `/memory`, the demo
- `web-app`: view `Memoria`, earlier Records and messages

## Impact

- Code repo `app` only. No new dependency: `sqlite3` is in the standard library.
- Personal data is on disk, in clear, in a git-ignored folder.
- Out of scope: saved Conversations (`05-memory-b`), search by meaning (`07-framework-rag`), hostile content in the memory and forgetting on request (`11-security`), editing the memory from the page.
