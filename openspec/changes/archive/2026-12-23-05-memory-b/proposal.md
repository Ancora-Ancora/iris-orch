# Proposal

## Why

The memory outlives a Conversation, the Conversation itself does not: closing the program loses what was being said. This slice saves it with its Archive and takes it up again. Source: `materiali/L12-materiali/spec-05_memory.md` (R2, `StateManager`, AC8, the checkpoint part of AC7), after `05-memory-a`.

## What Changes

- Checkpoints: a Conversation's messages and Archive, saved for its Owner and restored after a restart.
- The page saves the Conversation by itself after each finished Run and lists the saved ones in the menu; choosing one takes it up again (ADR-0011).
- A new Conversation asks for confirmation only when something would be lost.
- The chat: `/save [name]`, `/saved`, `--resume`.
- `python -m iris.demo_memoria ripresa`.

## Capabilities

### New Capabilities
- `saved-conversations`: Checkpoints, what they hold, whose they are

### Modified Capabilities
- `context`: a Conversation taken up again
- `cli`: saving and resuming in the chat, the demo
- `web-app`: saved Conversations in the menu, when a confirmation is asked

## Impact

- Code repo `app` only; two more tables in the file of ADR-0010; no new dependency.
- What is written in the page is on disk, in clear.
- Out of scope: deleting or renaming a saved Conversation, searching them, merging two programs that go on with the same one, resuming a Run cut in the middle.
