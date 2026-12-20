# Proposal

## Why

IRIS can be used only at a terminal, where what it did scrolls away among the answers. This change adds a page, opened on the person's own computer, that holds a Conversation and keeps what came of it in view, in the form chosen in `docs/prototypes/conversation-screen.md`. It is slice 9 of `docs/roadmap/iris.md` (epic `iris-aex.9`), a slice of our own: no course spec asks for it, and it anticipates a small part of capability 13 of `docs/product/iris.md`. It is built as ADR-0009 says. Approving from the page (ADR-0008) is the next slice, `web-approval`.

## What Changes

- `python -m iris.web` serves one page on this computer only, at port 8700, and holds one Conversation, with the same loop, Tools, limits and settings as `iris.chat`.
- The page shows requests and answers, the steps as they end and then folded, and a column with notes, reminders and what was not done. On a narrow screen the column becomes a sheet.
- Reloading or opening a second tab shows the same Conversation; a Run goes on with no page open; one Run at a time.
- "Nuova conversazione" starts again from nothing, also while IRIS is working.
- "Tieni a mente" makes a message Protected.
- Critical calls are always denied: the page says that they cannot be approved from there yet and shows the message that was prepared.
- The page speaks Italian. When the program, not the model, has to say how a Run ended, the page writes it from the Run record; the model's own words stay as they are.
- Requests that come from another site, or that name another address, are refused by code.
- `python -m iris.demo_pagina` serves the same page with a simulated model: no key, no network.
- `fastapi` and `uvicorn` become runtime dependencies (ADR-0009), `httpx2` a development one, for the tests of the server.

Out of scope: Approval from the page (`web-approval`); reaching the page from another device, sign-in and separate users; keeping Conversations; interrupting a Run without losing the Conversation; answers shown word by word; a dark theme; the measures of the Context in the page; the wiring that the commands repeat (`iris-qls`).

## Capabilities

### New Capabilities

- `web-app`: the page that holds a Conversation: what it shows, what the person can do from it, and who may use it.

### Modified Capabilities

- `cli`: the command that serves the page and its demo.
- `context`: the answer kept in a Conversation is the one of the Run record, which a page may show in other words when the program wrote it.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/live_conversation.py`, the package `iris/web/` with its static files (a font under the SIL Open Font License included), `iris/demo_pagina.py`, and their tests.
- Changed code: `iris/tools/send_message.py` (finding the recipient becomes a function of its own, same behaviour), `pyproject.toml`, `README.md`, `CLAUDE.md`. The loop, the gate, the context manager and `iris.chat` do not change.
- Orchestrator: `ui_paths` of `app` in `mra-flow.toml`, so that `/mra-qa-ui` checks the page.
- No fixed contract changes. A Run started from the page costs tokens as one of the chat does.
- Live runs: none of its own; the page adds nothing between the loop and the model.
