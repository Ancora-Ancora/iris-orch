# Design

## Context

See proposal.md - Why. What the approach stands on in `iris-app` (`d269e61`):
- `AgentLoop.run` is synchronous and blocks until the Run ends; `on_turn` fires when a Turn ends, its calls handled. Nothing is told when a Tool starts.
- A request to the model cannot be cancelled: both SDK clients wait up to 10 minutes, with no retries.
- The loop catches `ProviderError` and `ContextBudgetExceeded` only, the context manager catches any `Exception` of a summary request, and the loop swallows any `Exception` of `on_turn`. A `ConfigError` (no Claude sign-in) leaves `run` without a record.
- `ContextManager.measures` counts compactions and Restarts of the Conversation; `start` without `keep` drops the open Run.
- The preview of a critical call is one text in English; the recipient is found inside `iris/tools/send_message.py`.
- `iris/run_output.py` already prints warnings and verbose lines to standard error (`context_log`).

Decisions already taken: ADR-0006, ADR-0008 and ADR-0009; the screen, in `docs/prototypes/conversation-screen.md`.

Facts checked on 2026-12-19 in a scratch environment: `fastapi` 0.168.3 and `uvicorn` 0.58.0 install beside our dependencies; the test client of Starlette 1.11 uses `httpx2`, which the SDKs already bring; uvicorn can serve on a socket opened by us; Schibsted Grotesk is under the SIL Open Font License 1.1.

## Goals / Non-Goals

**Goals:**
- Threads, locks and abandoned Runs in one module that knows neither HTTP nor Italian.
- A thin page: what to show is decided on the server and tested with `pytest`.
- `web-approval` adds one operation and one field of the state, without moving anything.

**Non-Goals:**
- No change to the loop, the gate, the context manager or the chat.
- No pushed updates (SSE, WebSocket), no history of events, no partial state.
- No test in a browser inside the suite (`/mra-qa-ui` covers the browser).

## Decisions

- **Three layers**: `iris/live_conversation.py` (one live Conversation, neutral data), `iris/web/view.py` with `iris/web/texts.py` (state to what the page shows, in Italian, pure functions), `iris/web/server.py` (routes and protection). `iris/web/__main__.py` is the command, `iris/web/static/` the page.
- **One daemon thread per Run**, started by `ask`. The state is an immutable value replaced under a lock: readers never see half of a Turn. Alternative: an asynchronous loop. Rejected: it changes the loop and both Providers.
- **Abandoning a Run**: `complete` is wrapped, for the loop and for the summaries alike. The wrapper raises `_Abandoned` before and after the real request when its Conversation is no longer the open one. `_Abandoned` derives from `BaseException`, so the `except Exception` of the summaries does not take it for a failed summary and prints nothing. No Tool runs after it, because the calls of the late answer never reach the loop. The thread may stay blocked until the SDK gives up: it is a daemon and holds only the old Conversation.
- **A new Conversation builds everything anew** (store, Archive, registry, gate, context manager, loop) and keeps the Provider and the identity read at the start. The Provider may then serve two threads: both SDK clients allow it and ours keep no state between requests.
- **Identity of a Conversation**: a random id, sent with every action. A wrong one is refused: after a new Conversation, a page left behind can neither write in it nor close it.
- **Faults**: `ConfigError` and any other `Exception` of a Run become the `failure` of that exchange, with its kind; the Run is not kept, so the Context never holds it. An unexpected one is also logged with its stack trace, without the request.
- **Critical calls**: `ApprovalGate(registry, deny_all)`. When a Turn with a denied `send_message` ends, the live Conversation records recipient and text through `find_recipient(store, to, channel)`, taken out of `_SendMessage` and used by it too: one rule for who the recipient is. Alternative: reading the preview text back. Rejected: it parses a sentence meant for a person.
- **Notices**: compactions and Restarts are counted before and after each Run; a difference marks the exchange. The page draws the line above that request.
- **Who wrote the answer**: the model, when `final_message` equals the last Turn's message and is not blank; otherwise the page writes it from `stop_reason`. An `error` is: the budget, when `stop_detail` starts with `BUDGET_EXCEEDED`; an incomplete answer, when the last Turn has no calls and a finish reason other than `stop`; else the model not reached. Limits are read from the state, not from the detail.
- **What came of it** is read from the successful outcomes of `save_note` and `set_reminder` in the record, never from the store: no read of the store while another thread writes it, and the seed data cannot enter. Reminder dates are written in the computer's time zone, with Italian names kept in `texts.py` (no system locale).
- **Text**: `visible_only` is applied in the view to everything shown. The page builds its elements with `textContent` only; `innerHTML` and its relatives are not used, and a test on the static files says so. Line breaks are kept by the style.
- **Updates**: the page asks for the whole state every second, and at once after an action. It redraws only when the text of the answer changed, and only the exchanges that changed, so that open steps, focus, scroll and the text being written stay. It scrolls to the end only if it was already there.
- **Protection**, one ASGI layer in front of everything, static files and errors included:
  - `Host` must be `localhost:<port>` or `127.0.0.1:<port>`, else 403;
  - any method other than `GET` and `HEAD` needs an `Origin` equal to `http://` and that same `Host`, else 403;
  - every answer carries `Content-Security-Policy: default-src 'none'; script-src 'self'; style-src 'self'; font-src 'self'; img-src 'self'; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`;
  - no CORS header, and the automatic documentation pages of FastAPI are off (they load scripts from outside).
- **Start and end**: the command opens the socket on `127.0.0.1` itself, so that a busy port is our own error line, then hands it to uvicorn, with its access log off and its log set-up unused. Ctrl-C reaches uvicorn, which ends and raises it again; the command closes the live Conversation, ignores further interruptions as the chat does, prints the effects and returns 0.
- **Ports from 1024**: below, the system asks for privileges, and at 80 browsers leave the port out of `Host` and `Origin`.
- **Demo**: a Provider whose answer depends on the last request and on the outcomes after it, with a short pause so that the steps can be followed, and a Context budget small enough for a summary within about ten requests. `/mra-qa-ui` uses it: there are no credentials today.
- **Dependencies**: `fastapi>=0.168,<1` and `uvicorn>=0.58,<1` at run time, `httpx2` among the development ones.

### Between the page and the server

Private to this repo; the page and the server change together.

| Request | Body | Answers |
|---|---|---|
| `GET /` and `/static/...` | | the page and its files |
| `GET /api/conversation` | | 200, the whole state as the page shows it |
| `POST /api/requests` | `{conversation, text, keep}` | 200 the state; 409 `busy` or `closed`; 422 `blank` |
| `POST /api/conversation` | `{conversation}` | 200 the state of the new one; 409 `closed` |

A refusal is `{"error": "<code>"}`. The page writes its own words for each.

## Contract

N/A - no dependent repos touched.

## UI

- `/` the Conversation - roles: the person at the computer - states: empty with three examples, IRIS at work with steps, answer with folded and unfolded steps, stopped by a limit, model unreachable with `Dettagli`, incomplete answer, no written answer, fault outside the record, message kept in mind, request refused because IRIS is at work, server that does not answer - viewports: desktop, mobile
  preview: prototype docs/prototypes/conversation-screen.md
- `/` the column with what came of it (a sheet on a phone) - roles: the person at the computer - states: empty, notes and reminders, `Non fatto`, sheet closed and open - viewports: desktop, mobile
  preview: prototype docs/prototypes/conversation-screen.md
- `/` new Conversation, lines about summaries and Restarts, message not sent - roles: the person at the computer - states: button in the header, confirmation open, confirmation while IRIS works, line above a request, box of the message not sent - viewports: desktop, mobile
  preview: sketch accepted

```
IRIS                        [Nuova conversazione]  |  Questa conversazione
                                                   |  Simulato, non conservato
Cerca una ricetta e salvala in una nota            |
Ho salvato la ricetta del risotto.                 |  Note
> 2 passaggi                                       |  [ Risotto alla milanese ]
                                                   |
 I messaggi più vecchi sono stati riassunti.       |  Non fatto
 IRIS può ancora rileggerli.                       |  [ - Messaggio a Marta Rossi - ]
                                                   |
Scrivi a Marta che arrivo alle 8                   |
+-----------------------------------------------+  |
| Messaggio non inviato                         |  |
| Da questa pagina non è ancora possibile       |  |
| approvare gli invii.                          |  |
| A   Marta Rossi                               |  |
| Su  telegram, @marta_rossi                    |  |
| Arrivo alle 8.                                |  |
+-----------------------------------------------+  |
Ho preparato il messaggio, ma non è partito.       |

Nuova conversazione:
  Ricominciare da zero? Messaggi, note e promemoria di questa
  conversazione andranno persi.   [Ricomincia]  [Annulla]
```

The box is grey: yellow stays for what waits for the person (`web-approval`). On a phone the button stays in the header. Two differences from the prototype, both decided in the grill: a step appears only when it has ended, with no spinner of its own, and there is one light theme.

## Module design

### iris/live_conversation

- **Interface**: `LiveConversation(provider, identity, *, policy, controller, on_run=None, spawn=<daemon thread>)`.
  - `state() -> ConversationState`: immutable, never blocks on a Run. It holds `id`, `working`, the limits and the exchanges; each `Exchange` has `request`, `protected`, `turns`, `run` (`None` until it ends), `failure`, `compacted`, `restarted` and `unsent` (Turn, position, name, channel, address, text).
  - `ask(conversation, text, *, protected=False) -> None`: opens an exchange and returns at once. `Busy` while a Run is in progress, `Closed` for another id, `ValueError` for a blank text; nothing changes in those cases.
  - `restart(conversation) -> None`: abandons the Run in progress and opens a new Conversation; `Closed` for another id.
  - `close() -> tuple[dict, dict]`: abandons the Run, refuses any later action, returns the Mock store as it was at the start and as it is.
  - Every method may be called from any thread. At most one Run of the open Conversation is in progress. After `restart` or `close`, nothing the old Run does reaches the state, and it sends no further request.
  - `on_run(run, measures)` is called in the Run's thread after each Run kept; the command prints the verbose lines with it.
- **Seam**: the module itself. `spawn` is the port to the threads: a daemon thread in production, an immediate call in most tests, real threads with a Provider that waits on an event in the tests of abandoning. `provider` is the Gateway's port.
- **Rejected**: a log of events that each reader folds into a screen (every reader learns all the events, and we send the whole state anyway); a plain synchronous object shared with `iris.chat` (threads, abandoning and then the wait for an Approval would move into the server, and the chat would change now; the repeated wiring stays in `iris-qls`).
- **Callers**: `iris/web` and `iris/demo_pagina`; `web-approval`, which adds `decide(conversation, call, approved)` and the call that waits to the state, with its own gate in place of `deny_all`; a later channel such as Telegram.

## Risks / Trade-offs

- [Python's threads: a Tool may be running while `close` reads the store] → the Tools take microseconds and only append; in the worst case the effects of the rest of that Turn (at most 8 calls) are missing from the last list.
- [A blocked thread per abandoned Run, for up to 10 minutes] → daemon threads of one person's computer; they hold no lock.
- [Another program or user of the same computer can use the page] → accepted in the grill; written in the README.
- [The model is told that the person did not approve, though nobody asked] → accepted for one slice; the page's box says how it went.
- [An error only in the JavaScript escapes `pytest`] → the page only draws; `/mra-qa-ui` at verify, and the demo to try it by hand.
- [The course may choose another web stack] → ADR-0009: only `iris/web` would be redone.
- [Under WSL the browser runs on Windows] → `localhost` is forwarded to the loopback address of WSL; the prototype was used that way.
