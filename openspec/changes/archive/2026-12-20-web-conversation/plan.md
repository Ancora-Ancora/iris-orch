# web-conversation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `python -m iris.web` serves, on this computer only, a page in Italian that holds one Conversation with IRIS and shows what came of it.

**Architecture:** `iris/live_conversation.py` holds the open Conversation: threads, abandoning, immutable neutral state. `iris/web/view.py` and `iris/web/texts.py` turn that state into what the page shows, in Italian. `iris/web/server.py` has the routes and the protection. The page in `iris/web/static/` asks for the whole state every second and only draws.

**Tech Stack:** Python 3.13, FastAPI, uvicorn, pytest with Starlette's test client (`httpx2`); plain HTML, CSS and JavaScript, no build.

**Spec:** `openspec/changes/web-conversation/proposal.md`, `openspec/changes/web-conversation/specs/` (web-app, cli, context), `openspec/changes/web-conversation/design.md` (binding: Decisions, UI, Module design). Domain: orchestrator `GLOSSARY.md`, ADR-0006, ADR-0008, ADR-0009. Paths of this line are under `/home/pc/source/repos/iris/`.

## Global Constraints

- Worktree for every task: `/home/pc/source/repos/iris/.worktrees/web-conversation/app` (branch `change/web-conversation`). Python: `.venv/bin/python` there. Never run `-m live`. Never open anything under `materiali/`.
- `.venv/bin/python -m pytest -q` stays green (1186 passed, 20 deselected before this change; about 12 s). Tests never hit the network; loopback sockets are allowed.
- `iris/harness/`, `iris/gates/`, `iris/providers/`, `iris/schemas/`, `iris/chat.py`, `iris/run_output.py` and `iris/effects.py` do not change. Every contract listed in `CLAUDE.md` keeps its signature.
- Runtime dependencies added: `fastapi>=0.168,<1`, `uvicorn>=0.58,<1`. Development: `httpx2`. Nothing else.
- English: code, comments, docs, commits, terminal output. Italian: only what the person reads in the page, in `iris/web/texts.py` (sentences composed on the server) and `iris/web/static/index.html` (fixed labels and hidden notices). `app.js` holds no Italian.
- `iris/live_conversation.py` knows neither HTTP nor Italian. `iris/web/` holds no agent logic.
- Default port 8700; allowed 1024 to 65535; address `127.0.0.1`, never another.
- Tests with threads wait on events with a timeout, never on a fixed sleep, and end in a few seconds also when they fail.
- The implementer commits with the message given per task, and never pushes.

## Review Focus

1. The person sends a request, then starts a new Conversation and sends another before the old answer comes: the old thread never touches the new state, store or screen, also when it was writing a summary (Task 4).
2. The same call id twice in a Run, or a Tool's arguments that are not JSON: every step keeps its own outcome and text, and the page never fails to draw (Task 5).
3. A request with line breaks, emoji, an unpaired surrogate or 200 000 characters: pursued or explained, never a blank page or a server error (Tasks 3 and 7).
4. A second Ctrl-C while the effects are being printed, and Ctrl-C with a page open that keeps asking for the state: the command still ends in seconds with exit code 0 (Task 8).
5. The answer to an update that arrives after the answer to a later action: the page does not go back to the older state (Task 10).

---

### Task 1: [iris-aex.9.1] Web dependencies, package, font

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.1 web-conversation: web dependencies, package iris/web, font and licence`

**Files:** Modify `pyproject.toml`, `requirements.txt`, `CLAUDE.md` (the dependency rule). Create `iris/web/__init__.py`, `iris/web/static/index.html` (a title only, replaced in Task 10), `iris/web/static/fonts/SchibstedGrotesk.ttf`, `iris/web/static/fonts/OFL.txt`, `tests/test_web_package.py`.

- Font: `https://raw.githubusercontent.com/google/fonts/main/ofl/schibstedgrotesk/SchibstedGrotesk%5Bwght%5D.ttf` and `OFL.txt` of the same folder, unchanged. Only the upright one.
- `[tool.setuptools.package-data]`: `"iris.web" = ["static/*", "static/fonts/*"]`.
- `requirements.txt` gets the same three lines as `pyproject.toml`.
- `CLAUDE.md`: the rule names `fastapi` and `uvicorn` (ADR-0009: the page of `iris.web`) as runtime and `httpx2` (the test client of the server) as dev.

- [ ] Step 1: test: `importlib.resources.files("iris.web") / "static"` holds `index.html`, `fonts/SchibstedGrotesk.ttf` (starts with `b"\x00\x01\x00\x00"`) and `fonts/OFL.txt` (holds `SIL OPEN FONT LICENSE`). Run, expect FAIL.
- [ ] Step 2: implement; `uv pip install --python .venv/bin/python -e '.[dev]'`; whole suite PASS.
- [ ] Step 3: in a temporary directory outside the repo: a new 3.13 environment, `uv pip install <worktree>` (not editable), and check that the three files are in its `site-packages`. Report the output. Remove any `build/` left in the worktree. Commit.

### Task 2: [iris-aex.9.2] find_recipient

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.2 web-conversation: find_recipient taken out of send_message`

**Files:** Modify `iris/tools/send_message.py`, `tests/test_tools.py`.

**Produces:** `find_recipient(store: Store, to: str, channel: str | None = None) -> Contact` in `iris/tools/send_message.py`; raises `ToolError` with the same texts as today. `_SendMessage` uses it in `preview` and `__call__`.

- [ ] Step 1: tests: `find_recipient(Store(), "marta")` is `Marta Rossi` on `telegram` at `@marta_rossi`; an unknown name and an ambiguous one raise `ToolError`. Run, expect FAIL.
- [ ] Step 2: implement by moving `_recipient`; whole suite PASS with the existing tests unchanged. Commit.

### Task 3: [iris-aex.9.3] LiveConversation: state and ask

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.3 web-conversation: the live Conversation, one thread per Run`

**Files:** Create `iris/live_conversation.py`, `tests/test_live_conversation.py`.

**Consumes:** `find_recipient`; `AgentLoop`, `ContextManager`, `ContextArchive`, `TurnController`, `ApprovalGate`, `deny_all`, `build_registry`, `Store`. The wiring is the one of `_open` in `iris/chat.py`.

**Produces** (frozen dataclasses; sequences are tuples):
```python
class Busy(Exception): ...      # a Run is in progress
class Closed(Exception): ...    # the id is not the open Conversation's
class Fault(StrEnum): ACCESS = "access"; UNEXPECTED = "unexpected"

Failure(fault: Fault, detail: str)
Unsent(turn: int, position: int, name: str, channel: str, address: str, text: str)  # position from 0
Limits(turns: int, seconds: int | None, tokens: int | None)
Exchange(request: str, protected: bool = False, turns: tuple[Turn, ...] = (), run: AgentRun | None = None,
         failure: Failure | None = None, compacted: bool = False, restarted: bool = False,
         unsent: tuple[Unsent, ...] = ())       # property ended: run or failure is there
ConversationState(id: str, working: bool, limits: Limits, exchanges: tuple[Exchange, ...])

LiveConversation(provider: LLMProvider, identity: str, *, policy: ContextPolicy, controller: TurnController,
    on_run: Callable[[AgentRun, ContextMeasures], None] | None = None,
    spawn: Callable[[Callable[[], None]], None] = <start a daemon thread>)
  .state() -> ConversationState
  .ask(conversation: str, text: str, *, protected: bool = False) -> None
```
Rules:
- `ask`: the text is stripped and unpaired surrogates become `U+FFFD`; blank by `is_blank` → `ValueError`. Order of the checks: `Closed`, `Busy`, blank. `spawn` is called outside the lock.
- The state is replaced whole under a lock, at each Turn and at the end. `working` is False as soon as the exchange has ended, and the Run is kept before that.
- After `loop.run`: `context.keep(run, protected=protected)`, then the state, then `on_run(run, context.measures)`; an exception of `on_run` is logged and ignored.
- `compacted` and `restarted`: the counters of `context.measures` grew since the request was opened; checked at each Turn and at the end; both False in a failed exchange.
- A fault: `ConfigError` → `Failure(ACCESS, one_line(str(error)))`; any other exception, `SystemExit` included → `Failure(UNEXPECTED, <type name>)` and one error record with the type and the stack frames, without the exception's text. The Run is not kept.
- `unsent`: for each denied `send_message` of a Turn, by position, the Contact from `find_recipient` and the text stripped, as the Outbox would keep it.

- [ ] Step 1: tests, most with `spawn=lambda job: job()` and `ScriptedProvider`:
  - a fact then a question: two ended exchanges, and the second request holds the first request and its answer; after a Run stopped by `TurnController(max_turns=1)`, the next request holds that Run's `final_message`.
  - `ask(id, "/exit")` reaches the model as `/exit`; a text of three lines with an emoji arrives whole; `"a\ud800"` arrives as `"a\ufffd"`; 200 000 characters end in a Run with stop detail starting with `BUDGET_EXCEEDED`, and the next short request ends in an exchange too.
  - blank, wrong id: the exception, and the state is the same object as before.
  - real threads: a Provider that waits on an event after the first Turn (a note): the state shows one Turn, `working` True; a second `ask` raises `Busy`; after the event the Run is there and nobody read the state meanwhile.
  - one answer asking for a note and a message: the note's outcome is done, the message's is `DENIED`, `unsent == (Unsent(1, 1, "Marta Rossi", "telegram", "@marta_rossi", "Arrivo alle 8"),)`, the Outbox is empty (through the next requests' Tools or the store reached in the test by patching `Store`).
  - `protected=True` with a policy small enough to compact later: the message is still word for word in the last request; the exchange that caused the compaction, and only that, has `compacted`; a policy that forces a Restart gives `restarted`.
  - `ConfigError("no sign-in")` at the first request, then an answer: the first exchange has `ACCESS`, the second is ended with a Run, and its request does not hold the first text. The same with `RuntimeError("secret text")`: `UNEXPECTED`, detail `RuntimeError`, and the log does not hold `secret text`.
  - `on_run` gets the Run and the measures; raising in it changes nothing.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS, and the new file 20 times in a row without a failure. Commit.

### Task 4: [iris-aex.9.4] LiveConversation: restart, close, abandoned Runs

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.4 web-conversation: new Conversation, close and abandoned Runs`

**Files:** Modify `iris/live_conversation.py`, `tests/test_live_conversation.py`.

**Produces:** `.restart(conversation: str) -> None` (`Closed` for another id); `.close() -> tuple[dict, dict]`, the snapshots of the open Conversation's Mock store at its start and now; after it `ask` and `restart` raise `Closed`, and `state()` answers as before. Calling `close` twice gives the same result.

- `_Abandoned(BaseException)`, private, raised by the wrapper of `provider.complete` before and after the real request; the wrapper is what both the loop and the context manager receive. The Run's thread ends on it in silence.

- [ ] Step 1: tests with real threads and a Provider held on an event:
  - `restart` during a Run whose late answer asks for a note: the new state is empty with a new id, and a new `ask` is answered, before the event is set; after it, once the old thread has ended, the new state is unchanged, the old store has no new note, and the old Run sent no further request.
  - the same while the old Run waits for a summary: no warning is logged.
  - the old id in `ask` and `restart`: `Closed`, state unchanged. Of two threads calling `restart` with the same id, one succeeds.
  - after a Conversation with a note, `restart`, then a request: its messages hold nothing of the earlier ones, and a new note has the same id the first one had.
  - `close` after a note: `effect_lines(*live.close())` has the one line of the note; during a Run held on the event it returns at once.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS, and the file 20 times in a row. Commit.

### Task 5: [iris-aex.9.5] View: exchanges in Italian

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.5 web-conversation: what the page says of each request`

**Files:** Create `iris/web/texts.py`, `iris/web/view.py`, `tests/test_web_view.py`.

**Consumes:** the records of Task 3; `visible_only`, `is_blank`; `BUDGET_EXCEEDED`; `Outcome.status`.

**Produces:** `page(state: ConversationState) -> dict` in `iris/web/view.py`, JSON-ready:
```
{"id", "working", "exchanges": [{"request", "kept", "notice", "steps": [{"status", "text", "detail"}],
  "steps_title", "unsent": [{"name", "channel", "address", "text"}], "stopped", "answer", "details", "ended"}]}
```
`status` is `done`, `denied` or `failed`; `notice`, `detail`, `steps_title`, `stopped`, `answer`, `details` are text or `None`. Every text passes through `visible_only`. Nothing here raises for odd arguments or outcomes: what cannot be read is left out of the sentence.

Exact texts (`texts.py`):

| Case | Text |
|---|---|
| `search_web` done / failed | `Ha cercato «{query}»` / `Ricerca «{query}» non riuscita` (without a readable query: `Ha cercato sul web` / `Ricerca non riuscita`); detail: the titles found, one per line, or `Nessun risultato` |
| `save_note` | `Ha salvato una nota`, detail the content / `Nota non salvata` |
| `set_reminder` | `Ha creato un promemoria`, detail `{text}, {date}` / `Promemoria non creato` |
| `recall` | `Ha cercato tra i ricordi`, detail `Nessun ricordo` when empty / `Ricerca tra i ricordi non riuscita` |
| `read_archive` | `Ha riletto l'archivio` / `Rilettura dell'archivio non riuscita` |
| `send_message` done / denied / failed | `Ha inviato un messaggio a {name}` / `Messaggio a {name} non inviato` / `Messaggio non inviato` |
| any other Tool | `{tool name}: fatto`, `: negato`, `: non riuscito` |
| failed step | detail: the outcome's error text |
| `steps_title` | none; the only step's text; `{n} passaggi`, plus `, 1 non riuscito` or `, {k} non riusciti` (every status but done) |
| date | `domenica 20 dicembre 2026, 17:00`, in the computer's time zone |
| notice | `I messaggi più vecchi sono stati riassunti. IRIS può ancora rileggerli.`; on a Restart, alone, `Ho ricominciato con l'essenziale: alcuni dettagli ora sono solo in archivio.` |
| limits | stopped `Fermata prima di finire`; answer `Mi sono fermata prima di finire: ho raggiunto il limite di {n} turni.` (`secondi`, `token`; singular `1 turno`, `1 secondo`, `1 token`) |
| model not reached | stopped as above; answer `Non riesco a raggiungere il modello.`; details: `stop_detail` |
| budget | stopped as above; answer `Non ci sta più nulla: scrivi un messaggio più breve o apri una nuova conversazione.`; details: `stop_detail` |
| incomplete answer | stopped `Risposta incompleta`; answer: the model's text, or `Il modello si è interrotto prima di rispondere.`; details: `stop_detail` |
| no text from the model | answer `Non ho scritto una risposta: qui sotto trovi cosa ho fatto.`; with no steps `Non ho scritto una risposta.` |
| fault `ACCESS` | stopped as for limits; answer `Non ho accesso al modello. Non ricorderò questa richiesta.`; details: the detail |
| fault `UNEXPECTED` | the same; answer `Qualcosa è andato storto. Non ricorderò questa richiesta.`; details: the detail |

Rules: how to tell the kinds of `error` and who wrote the answer are in design.md (*Who wrote the answer*). Calls with no outcome are not steps. Steps and outcomes are matched by position, never by call id. Limits come from `state.limits`.

- [ ] Step 1: tests, on Runs produced by the real `LiveConversation` with scripted Providers where the case can be produced so, else on records built by hand: one per row of the table; two calls with the same id and different outcomes; arguments `not json`, `[]` and `{"query": 5}`; a Tool named `paint`; `U+202E` in an answer and in a note gives a space; `<img src=x onerror=alert(1)>` is unchanged; a failed then a good reminder gives `2 passaggi, 1 non riuscito`; `json.dumps(page(state))` works; a Run in progress has `ended` False and `answer` None.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Commit.

### Task 6: [iris-aex.9.6] View: the column

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.6 web-conversation: the column with what came of the Conversation`

**Files:** Modify `iris/web/view.py`, `iris/web/texts.py`, `tests/test_web_view.py`.

**Produces:** `page(state)["column"] = {"messages", "reminders", "notes", "missed", "summary"}`; each list holds `{"title", "text", "exchange"}` (`exchange`: position from 0), in order of time. `summary`: `Ancora niente di fatto`, `1 cosa fatta`, `{n} cose fatte` (messages, reminders and notes).

- Note: title the first line of the content, text the rest or `None`. Reminder: title its text, text its date. Message: title the recipient's name, text the message. Missed: title the step's text (`Messaggio a Marta Rossi` for a denied message, without `non inviato`), text its detail.
- Missed: every denied call; a failed one only when no later call of the same Tool in the same request was done. Turns of a Run in progress count too. Ids already in the Mock store never appear, because only outcomes are read.

- [ ] Step 1: tests: a search, a note and a reminder; a new Conversation has empty lists though the seed has notes; a reminder failed then set is not missed, failed alone is; done then failed is missed; a denied message; three exchanges with the right `exchange`; the summaries for 0, 1 and 2.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Commit.

### Task 7: [iris-aex.9.7] Server: routes and protection

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.7 web-conversation: the server of the page and its protection`

**Files:** Create `iris/web/server.py`, `tests/test_web_server.py`.

**Produces:** `create_app(live: LiveConversation, port: int) -> FastAPI`; the routes, codes and headers of design.md (*Between the page and the server*, *Protection*). Refusals: `{"error": "busy" | "closed" | "blank" | "invalid"}` with 409, 409, 422, 422 (`invalid`: a body that is not the declared one; the received text is never in the answer). 403 has an empty body. Automatic documentation off. Anything but `http` and `lifespan` (a WebSocket) is refused.

- The protection is one ASGI class around the whole application: exactly one `Host` header; for methods other than `GET` and `HEAD`, exactly one `Origin`. The security headers are on every answer: 200, 403, 404, 405, 422, 500, static files.

- [ ] Step 1: tests with `TestClient(app, base_url="http://localhost:8700")`:
  - the state; a request with the right `Origin` gives 200 and the state with the exchange; blank 422, busy 409, old id 409 for both actions with the state unchanged; a body with a missing or extra field 422 without the received text; a text with an escaped lone surrogate gives 200 or 422, never 500.
  - `Host`: `localhost:8700` and `127.0.0.1:8700` pass; `evil.example:8700`, `localhost`, `localhost:8701`, `[::1]:8700` give 403 on `/`, `/api/conversation` and a static file, and nothing of the Conversation is in the answer.
  - `Origin` on both actions: missing, `null`, `http://evil.example`, `http://localhost:8701`, `https://localhost:8700`, and `http://127.0.0.1:8700` with `Host: localhost:8700` give 403 and change nothing.
  - the headers on each kind of answer; no `Access-Control-Allow-Origin`; `/docs`, `/redoc`, `/openapi.json` give 404; `/static/../server.py` and its encoded form give no file.
  - a Provider that raises `ProviderError("down")`: the state tells it under `details`, and the next request is answered; the same for `ConfigError`.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Commit.

### Task 8: [iris-aex.9.8] Command iris.web

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.8 web-conversation: python -m iris.web`

**Files:** Create `iris/web/__main__.py`, `tests/test_web_command.py`. Modify `iris/web/server.py`, `README.md` (Usage), `CLAUDE.md` (Commands; callers that never name a vendor).

**Produces:**
- `iris/web/server.py`: `parse_port(value: str | None) -> int` (default 8700; `ConfigError` `--port must be a whole number from 1024 to 65535`); `open_socket(port: int) -> socket` on `127.0.0.1`, listening (`ConfigError` `port {port} is not available: {reason}`); `serve(live: LiveConversation, listener: socket, port: int) -> None`, which prints `http://localhost:{port}` on standard output, flushed, and returns or raises `KeyboardInterrupt` when interrupted. uvicorn: no access log, no log set-up, `timeout_graceful_shutdown=2`.
- `iris/web/__main__.py`: `main(argv: list[str] | None = None) -> int`.

Order at the start: options, settings, provider, identity, port, socket; nothing is served after an error. With `--verbose` the provider line of the chat, `context_log(True)`, and after each Run `stop_line` and `measures_line`. `limits_warning` as the chat. At the end: `live.close()`, further interruptions ignored, `print_effects`, exit 0; the SIGINT handler restored as in `iris/chat.py`.

- [ ] Step 1: tests, in process (`create_provider` patched, `serve` replaced by a function that uses the test client) and on real child processes with a fake Provider, as `tests/test_chat.py` does:
  - the address on standard output, the page answering there, another port; the listener's address is `127.0.0.1`.
  - `--max-turns 1` with a call: the state tells the limit of 1 turn.
  - port in use, no key, `--port 80`, `--port molti`, `--port 70000`: one `iris: ` line, exit 1, no stack trace.
  - quiet by default; with `--verbose` the call's status and the measures, and neither request nor answer.
  - SIGINT after a note: the effects hold the note, exit 0; SIGINT with the Provider blocked and a client asking for the state in a loop: exit 0 within 5 seconds, no `Traceback`; a second SIGINT right after the first: the same.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Step 5: document, in README: the command, its options, that nothing is kept, that critical calls are denied for now, and who can use the page (any program or user of this computer; no other device). Commit.

### Task 9: [iris-aex.9.9] Demo with a simulated model

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.9 web-conversation: demo of the page with a simulated model`

**Files:** Create `iris/demo_pagina.py`, `tests/test_demo_pagina.py`. Modify `README.md`, `CLAUDE.md`.

**Consumes:** `parse_port`, `open_socket`, `serve`.

**Produces:** `DemoProvider(pause: float = 1.0)`, an `LLMProvider` with no state, whose answer depends only on the messages; `REQUESTS: tuple[str, ...]`; `main(argv=None) -> int` with `--port` only. It prints that the model is simulated and the requests to try, then serves with a real identity file, `TurnController(max_turns=4)` and a budget such that sending `REQUESTS` in order, then the long one again up to ten requests in all, causes at least one compaction and no budget error.

| Request | What happens |
|---|---|
| `Cerca una ricetta e salvala in una nota` | a search, a note, an answer |
| `Ricordami di chiamare il dentista` | a reminder refused (no offset in the date), then set for the next day at 9, an answer |
| `Scrivi a Marta che arrivo alle 8` | a message denied, an answer that says it was not sent |
| `Continua a cercare finché non ti fermi` | searches until the limit |
| `Fai finta che il modello non risponda` | `ProviderError` |
| `Raccontami una storia lunga` | a long answer of several paragraphs |
| anything else | an answer that says it is simulated and names what can be asked |

A summary request (no Tools and the summary instructions) gets a short summary.

- [ ] Step 1: tests with `pause=0` through `create_app`: each request and what the state shows of it; the compaction notice within ten requests; no environment variable needed; `main` prints that the model is simulated.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Step 5: document. Commit.

### Task 10: [iris-aex.9.10] Page: the Conversation

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.10 web-conversation: the page with the Conversation`

**Files:** Create `iris/web/static/app.js`, `iris/web/static/style.css`, `tests/test_web_static.py`. Modify `iris/web/static/index.html`.

**Look:** variant D of the prototype: `git show prototype/conversation-screen:iris/prototype_web/style.css` (and `variants.js`, function `VariantD`) in this repo, and the screenshots in `/home/pc/source/repos/iris/docs/prototypes/conversation-screen/`. Same colours, sizes and layout; only the rules D uses; no switcher. The column and the sheet are Task 11: here the thread takes its place in the two-column layout and the column is an empty `aside` with its heading.

**Behaviour** (design.md, *Updates*; spec web-app):
- Elements built with `createElement` and `textContent`. Labels and notices come from `index.html`: hidden elements shown when needed, `<template>` for repeated ones.
- Examples when empty: `Cerca una ricetta e salvala in una nota`, `Ricordami di chiamare il dentista`, `Scrivi a Marta che arrivo alle 8`; choosing one sends it.
- Order inside an exchange: notice above it; request; `Tenuto a mente per tutta la conversazione`; box `Messaggio non inviato` (grey) for each unsent message; `stopped`; answer; `Dettagli` folded; steps folded under their title. While it runs: the steps in a list, then `IRIS ci sta lavorando`.
- One request in flight to the server at a time for updates; each answer carries the number of its request, and an answer older than the last one applied is dropped. The next update starts one second after the last ended.
- Sending: the text stays in the box until the server accepts it; on `busy`, `closed` or no answer it stays, with a notice; after acceptance the box and `Tieni a mente` are cleared. The button is disabled while IRIS works or the server does not answer; writing stays possible.
- `IRIS non risponde. Riprovo da sola.` after a failed update; gone at the first good one.
- Enter sends, Shift with Enter breaks the line, Enter while composing a character (`isComposing`) does nothing.
- The state of the Run is announced to screen readers by a polite live region that holds only the last answer or notice, not the whole thread.

- [ ] Step 1: tests in `tests/test_web_static.py`: through the server, `/`, `app.js`, `style.css` and the font answer with the right types; no file but `OFL.txt` holds `http://`, `https://` or `//` followed by a host; `app.js` holds none of `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document.write`, `eval(`; `index.html` has no inline script, style or event attribute (the policy would refuse them). Run, expect FAIL.
- [ ] Step 2: implement. Step 3: whole suite PASS.
- [ ] Step 4: check in a browser on the demo, with a Playwright script kept outside the repo in `/home/pc/source/repos/iris/.worktrees/web-conversation/qa-ui/` (`playwright` 1.64.0 is installed there; headless Chromium works), at 1366×900 and 390×844: every request of the demo; markup in a request shown as text; reload during a Run; two pages; steps unfolded and a half-written text with its cursor survive three updates; the server killed and started again; a delayed answer to an update (with `page.route`) after a sent request does not bring the old state back; no console error, no request outside `localhost`. Compare with the screenshots. Report what was checked and the screenshot paths. Commit.

### Task 11: [iris-aex.9.11] Page: column, sheet, new Conversation

Worktree: `.worktrees/web-conversation/app`. Commit: `iris-aex.9.11 web-conversation: column, sheet on narrow screens, new Conversation`

**Files:** Modify `iris/web/static/index.html`, `app.js`, `style.css`, `tests/test_web_static.py`.

**Behaviour:**
- Column: heading `Questa conversazione`, `Simulato, non conservato`, then `Messaggi inviati`, `Promemoria`, `Note`, `Non fatto` (dashed items), each only when not empty; with none, `Qui trovi note, promemoria e messaggi di questa conversazione.` An item is a button: it brings its request into view, marks it and moves the focus there.
- Up to 760 pixels: the column is a sheet, closed at first, opened and closed by the bar above the box, which shows `column.summary` with `Apri` or `Chiudi` and `aria-expanded`; Escape closes it; choosing an item closes it.
- `Nuova conversazione` in the header, on every width, also while IRIS works and not while the server does not answer. It opens a `<dialog>` shown with `showModal()`: `Ricominciare da zero? Messaggi, note e promemoria di questa conversazione andranno persi.`, `Ricomincia`, `Annulla` (focused first). Escape cancels. On `closed` the page shows the open Conversation.
- A change of id in the state clears folds, marks and the open sheet, and keeps the text being written.
- Every control has a visible focus and is at least 40 pixels high; nothing scrolls sideways at 390 pixels, long words and addresses included.

- [ ] Step 1: static test: `index.html` holds the `dialog` and the labels above. Run, expect FAIL.
- [ ] Step 2: implement. Step 3: whole suite PASS.
- [ ] Step 4: check in a browser as in Task 10, at both sizes: an item leads to its request; sheet open, item, closed; new Conversation confirmed, cancelled, confirmed while IRIS works; a page left behind; the whole path with the keyboard alone (send, unfold, item, dialog); a 300-character word. Compare with the screenshots and with the sketch of design.md. Report as in Task 10. Commit.
