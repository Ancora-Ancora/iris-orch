# Proposal

## Why

From the page of the Conversation IRIS can prepare a message but never send it: every critical call is denied, because ADR-0006 let only a person at a terminal approve. ADR-0008 makes the page a second place to approve, on the same real effect and with every doubt a denial; this change builds it, in the form chosen in `docs/prototypes/conversation-screen.md` (the Approval in the thread, a pointer in the column). It is slice 10 of `docs/roadmap/iris.md` (epic `iris-aex.10`), a slice of our own with no course spec, after `web-conversation`. Its decisions come from the grill of 2026-12-20: the term **Pending call** and the amended ADR-0008 (closing or reloading the page is not a doubt).

## What Changes

- A critical call of a Run started from the page becomes a **Pending call**: the Run waits, the page shows in the thread `Invio questo messaggio?` with the recipient's full name, channel, address and whole text, `Invia a <nome>` and `Non inviare`, and `Aspetta te` on top of the column. The box for a new request says `Prima decidi sul messaggio in attesa`.
- Only the person's answer, a new Conversation or the end of the server ends a Pending call; the last two are denials. Closing or reloading the page is not: the question waits, with nothing sent, and every page shows it.
- Every answer names the Conversation and the number the server gave the question; the first answer wins, later ones are refused and change nothing, and the page that sent them shows the real outcome; when its Conversation had already ended, it says that nothing was sent with that answer and shows the one open now.
- After a yes, until the outcome is known, the box says `Invio in corso` with no buttons. Then it turns grey: `Messaggio inviato`; `Messaggio non inviato` with `Hai scelto di non inviarlo.`; or, approved but failed, `Messaggio non inviato` with `L'invio non è riuscito.` and the cause under `Dettagli`. The sentence that sending cannot be approved from the page yet goes. The name of a message sent comes from the Contact.
- The column lists every message put to the person and not sent among what was not done, also when a later message of the same request is sent.
- Several critical calls in one Turn are asked one at a time, in order, each decision binding its own call.
- A message that has just appeared, or that the sheet or the confirmation has just stopped covering, cannot be answered for about one second, with both answers looking disabled: a double click or tap meant for something else never sends or denies it.
- Steps of a Turn show as soon as their outcome is known, so the steps before a Pending call are in view while it waits.
- The time a Pending call waits does not count towards the Run's time limit.
- While a call waits the tab's title is `Aspetta te · IRIS` and assistive technology hears it once; the focus never moves by itself; no notifications nor sounds.
- The confirmation of a new Conversation adds `Il messaggio a <nome> in attesa non verrà inviato.` while a call waits.
- The demo asks for real before its message and answers according to the outcome, and suggests a seventh request, `Salva la ricetta e scrivi a Marta`, with a note and a message in the same Turn.

Out of scope: critical tools other than `send_message` (none exists); approving from another device or channel; a limit of its own for the wait; notifications of the system; deferred work, which still cannot perform critical actions (ADR-0008).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `approval`: the page of the Conversation is a second place where a person approves (ADR-0008); the rule of the terminal applies to the terminal commands.
- `web-app`: critical calls are asked in the page instead of denied; answering a Pending call; steps as they end; the wait outside the time limit; a new Conversation while a call waits.
- `cli`: the page demo shows an Approval and a message sent.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- Changed code: `iris/live_conversation.py` (the Pending call, `decide`, a gate of its own in place of `deny_all`, the steps of the Turn in progress, a clock without the waits), `iris/tools/send_message.py` (`effect`, the one source of what is shown and what is sent), `iris/web/server.py` (one route), `iris/web/__main__.py` (the text of `--help`), `iris/web/view.py`, `iris/web/texts.py`, `iris/web/static/` (box states, column, title, confirmation), `iris/demo_pagina.py`, `README.md`, `CLAUDE.md`, and their tests. The behaviour of the loop (a docstring of `iris/harness/tool_turn.py` aside), `ApprovalGate`, `ask_on_terminal`, the registry and `iris.chat` does not change.
- No fixed contract changes (`ApprovalGate.request(call) -> bool` stays). No new dependency.
- Live runs: none of its own; the page adds nothing between the loop and the model.
