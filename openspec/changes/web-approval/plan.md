# web-approval Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A critical call of a Run started from the page becomes a Pending call that the person approves or denies in the page.

**Architecture:** `iris/live_conversation.py` gains a gate of its own (`_PageGate`) that puts the Pending call in the immutable state and waits on a private `_Question`; `decide` answers it, `restart`/`close` wake it with a denial. A `_Watched` registry records outcomes as they happen, a `_PausingController` leaves waits out of the time limit. The view, one new route, the demo and the static page follow.

**Tech Stack:** Python 3.13, FastAPI/uvicorn (ADR-0009), pytest, plain JS/HTML/CSS without build; Playwright only for checks by hand.

**Spec:** `openspec/changes/web-approval/proposal.md`, `openspec/changes/web-approval/specs/` (approval, web-app, cli), `openspec/changes/web-approval/design.md` (binding). Domain: `GLOSSARY.md` (**Pending call**, Approval, Denial), ADR-0006, ADR-0008.

**Worktree for every task:** `/home/pc/source/repos/iris/iris-orch/.worktrees/web-approval/app` (branch `change/web-approval`). Tests: `.venv/bin/python -m pytest -q` (whole suite ~35 s; no network). Commit message of each task: `<bd-id> web-approval: <summary>` as given per task.

## Global Constraints

- The loop (`iris/harness/*`), `iris/gates/approval.py`, `iris/tools/*`, `iris/chat.py` do not change. `ApprovalGate.request(call) -> bool` stays the contract.
- No new dependency. Tests never hit the network.
- Page texts in Italian, exactly as the specs write them: `Invio questo messaggio?`, `Invia a <nome>` (first word of the Contact's name, e.g. `Invia a Marta`), `Non inviare`, `Aspetta te`, `Prima decidi sul messaggio in attesa`, `Messaggio inviato`, `Messaggio non inviato`, `Hai scelto di non inviarlo.`, `L'invio non è riuscito.`, `Il messaggio a <nome> in attesa non verrà inviato.`, `Aspetta te · IRIS`, `Messaggio a <nome>: aspetta la tua decisione`.
- Whatever the person, the model or a Tool wrote is shown as text only, through `visible_only` (web-app "Text is never code").
- A yes is never read from anything but `decide(..., approve=True)` on the open question; every doubt is a denial (ADR-0008).

## Review Focus

- A yes that arrives while `restart`/`close` runs: must never send (test in Task 2: `close` then `decide` yes, and a yes racing a `restart` from another thread, 50 rounds).
- `decide` with a number of an earlier Conversation that equals nothing open: `NotOpen`, nothing changes (Task 2).
- An approved message whose sending fails (e.g. the Contact removed between preview and send is impossible in the Mock store; simulate with a registry tool raising): the outcome is failed, the view says `L'invio non è riuscito.` (Tasks 2, 4).
- A Turn with a refused call (invalid arguments), then a critical call: the Pending call's position is 1, not 0 (Task 1/2).
- Two critical calls in one Turn where the first is denied: the second is still asked (`handle_calls` asks every call) and its own decision binds it (Task 2).

---

### Task 1: [iris-aex.10.1] Steps of the Turn in progress recorded at once

**Files:** Modify `iris/live_conversation.py`; Test `tests/test_live_conversation.py`.

**Interfaces:**
- Produces: `Exchange.current: tuple[Outcome, ...] = ()` (`Outcome` from `iris.harness.tool_turn`): outcomes of the Turn in progress, in call order; emptied in the same state replacement that appends the Turn to `turns`.
- Produces: `class _Watched` in `live_conversation.py`, wrapping the `ToolRegistry` that `_Conversation` builds, with every public method of `ToolRegistry` (`register`, `specs`, `risk`, `check`, `preview`, `execute`) delegating to it; `check` returning a refusal and `execute` call `record(Outcome(call, result))`. `_Conversation` gets `record(outcome)` that appends to the last exchange's `current` through `LiveConversation._update` (False → raise nothing here; the Run stops at the provider as today).
- The loop, the context manager and the gate receive the `_Watched` in place of the registry.

- [ ] **Step 1: Failing tests** — `test_a_step_shows_before_its_turn_ends`: a scripted Provider answers one Turn with `save_note` then `search_web`, where `search_web` is replaced (via a test tool registered on the registry, or a Provider that blocks on an `Event` at the next request) so that the state can be read between the two; assert `state().exchanges[-1].current` holds the note outcome with status `done` while `turns == ()`, and after the Turn ends `current == ()` and the Turn is in `turns`. `test_watched_has_every_public_method_of_the_registry`: `{n for n in dir(ToolRegistry) if not n.startswith("_")} <= {n for n in dir(_Watched) if not n.startswith("_")}`. `test_a_refused_call_is_recorded_at_once`: a call with invalid arguments shows in `current` as `failed`.
- [ ] **Step 2:** Run them: FAIL (`current` missing).
- [ ] **Step 3:** Implement `_Watched` and `Exchange.current`; `_add_turn` sets `current=()` with the new Turn.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q`: all pass.
- [ ] **Step 5:** Commit `iris-aex.10.1 web-approval: steps of the Turn in progress recorded at once`.

### Task 2: [iris-aex.10.2] Pending call: _PageGate, decide, Asked, wake-up on restart and close

**Files:** Modify `iris/live_conversation.py`, `iris/web/view.py` (only to read `asked` in place of `unsent`, same output as today for denied messages), tests `tests/test_live_conversation.py`, `tests/test_web_view.py` (fixtures building `Unsent` move to `Asked`).

**Interfaces:**
- Consumes: Task 1's `_Watched`, `Exchange.current`, `_Conversation.record`.
- Produces:
  - `class NotOpen(Exception)`: the number is not the open question.
  - `class Answer(StrEnum): WAITING = "waiting"; YES = "yes"; NO = "no"`.
  - `@dataclass(frozen=True) class Asked: number: int; turn: int; position: int; name: str; channel: str; address: str; text: str; answer: Answer` — replaces `Unsent` (removed); `turn` is the index the Turn will have (`len(exchange.turns) + 1`), `position` is `len(exchange.current)` when asked; `text` stripped.
  - `Exchange.asked: tuple[Asked, ...] = ()` replaces `Exchange.unsent`.
  - `ConversationState.pending -> Asked | None` (property): the `Asked` with `answer is WAITING` in the last exchange, if any.
  - `LiveConversation.decide(conversation: str, number: int, *, approve: bool) -> None`: `Closed` (other id, or after `close`), `NotOpen` (no open question with that number); else sets the answer and the state shows it before returning.
  - `class _PageGate(ApprovalGate)`, overriding `request(call) -> bool`; `class _Question` (number, `threading.Event`, answer).
- Behaviour (design.md "Decisions"): the number comes from one counter of the `LiveConversation` (`itertools.count(1)`), taken under the lock. `_PageGate.request`: resolve the Contact with `send_message.find_recipient(store, to, channel)` from the call's arguments (any error → append a DENIED outcome, return False); if the Conversation is abandoned → record DENIED, return False without asking; else under the lock publish `Asked(..., WAITING)` (state replacement keeps `working=True`), wait on the Event without the lock, then under the lock read the answer and `abandoned`: approve only for YES on a Conversation not abandoned. On no: record `Outcome(call, ToolResult(call.id, "", DENIED))` in `current` and set the `Asked` to NO; on yes set it to YES (the execute outcome is recorded by `_Watched`). `restart`/`close`: under the same lock set `abandoned` then set the Event of the open question (if any) with answer NO. Never raise `_Abandoned` in the gate. `_add_turn` no longer computes `unsent`.
- `deny_all` is no longer imported by `live_conversation.py`.

- [ ] **Step 1: Failing tests** (real threads, `spawn` default, a scripted Provider, poll `state()` with a 5 s timeout helper `_until(predicate)`):
  - `test_a_yes_in_the_page_sends_one_message`: request leading to `send_message` to `marta`; wait for `pending`; assert `pending.name == "Marta Rossi"`, channel `telegram`, address `@marta_rossi`; `decide(id, pending.number, approve=True)`; Run completes; the Outbox (store snapshot via `close()`) holds exactly one message.
  - `test_a_no_in_the_page_denies`: same, `approve=False` → outcome error `DENIED`, no message, `asked[0].answer is Answer.NO`.
  - `test_the_first_answer_wins`: `decide` no, then `decide` yes on the same number → `NotOpen`, no message.
  - `test_a_yes_after_a_new_conversation_is_refused`: pending in A; `restart(A)`; `decide(A, n, approve=True)` → `Closed`; `decide(B, n, approve=True)` → `NotOpen`; no message in either store; no further Provider request for A.
  - `test_close_wakes_a_pending_call_with_a_denial`: pending; `close()` returns at once; the Run's thread ends within 5 s; no message; the Provider got no further request.
  - `test_two_critical_calls_are_asked_one_at_a_time`: one Turn with messages to Marta then Luca; only one `pending` at a time; yes then no → only Marta's message; `asked` has YES then NO.
  - `test_a_pending_call_waits_across_reads`: 100 `state()` reads keep the same `pending`, nothing sent.
  - `test_a_refused_call_before_a_critical_one`: Turn with an invalid `save_note` then a message → `pending.position == 1`.
  - `test_a_yes_racing_a_restart_never_sends` (50 rounds, two threads).
  - Keep `tests/test_approval.py` unchanged and green.
- [ ] **Step 2:** Run: FAIL.
- [ ] **Step 3:** Implement as above; in `view.py` read `exchange.asked` where it read `exchange.unsent`, considering only `Asked` with answer NO as "not sent" (the page output for denied messages stays as today until Task 4).
- [ ] **Step 4:** Whole suite passes.
- [ ] **Step 5:** Commit `iris-aex.10.2 web-approval: Pending call decided in the page, woken by restart and close`.

### Task 3: [iris-aex.10.3] Waits left out of the time limit

**Files:** Modify `iris/live_conversation.py`; Test `tests/test_live_conversation.py`.

**Interfaces:**
- Consumes: Task 2's wait in `_PageGate`.
- Produces: `class _PausingController(TurnController)`, built per `_Conversation` with the shared controller's `max_turns`, `max_seconds`, `max_tokens`, `clock`; `waited: timedelta` of the current Run, reset when a Run starts (in `_pursue`), increased by each wait measured with `clock`; `check_budget(run)` checks `dataclasses.replace(run, started_at=run.started_at + waited)`.

- [ ] **Step 1: Failing test** `test_the_wait_does_not_count_towards_the_time_limit`: controller `TurnController(max_seconds=60, clock=fake)`; the test moves `fake` 5 minutes forward while a call is pending, then approves; the Run stops as `completed`, one message sent, `run.ended_at == fake()` at the end (wall-clock kept).
- [ ] **Step 2:** FAIL (stops as max time). **Step 3:** implement. **Step 4:** suite passes.
- [ ] **Step 5:** Commit `iris-aex.10.3 web-approval: waits left out of the time limit`.

### Task 4: [iris-aex.10.4] View: the Pending call, its three outcomes and Aspetta te

**Files:** Modify `iris/web/view.py`, `iris/web/texts.py`; Test `tests/test_web_view.py`.

**Interfaces:**
- Consumes: `Asked`, `Answer`, `ConversationState.pending`, `Exchange.current`.
- Produces (JSON of `page(state)`):
  - per exchange `"messages": [{"number", "outcome", "name", "channel", "address", "text", "details"}]` in place of `"unsent"`, one per `Asked`, where `outcome` is `"waiting" | "sent" | "refused" | "failed"` (YES + step done → sent; NO → refused; YES + step failed → failed with `details` = the step's error); the box texts come from the page (Task 8), the outcome sentences from `texts`: `MESSAGE_SENT = "Messaggio inviato"`, `MESSAGE_NOT_SENT = "Messaggio non inviato"`, `NOT_SENT_BY_CHOICE = "Hai scelto di non inviarlo."`, `SEND_FAILED = "L'invio non è riuscito."`, given in each item as `"title"` and `"why"`.
  - top level `"pending": {"number", "exchange", "name", "button": "Invia a <first word of name>"} | null`.
  - the steps of an exchange include those of `current` (after those of `turns`).
  - column: `"waiting": {"title": "Aspetta te", "text": "Messaggio a <nome>", "exchange": i} | null`; a message sent is listed under `messages` with the Contact's name (from `Asked`, never the call's `to`); a refused one under `missed` as today; a failed one under `missed` with its error.
- The constant/sentence that sending cannot be approved from the page is removed from `texts.py` if present.

- [ ] **Step 1: Failing tests** in `tests/test_web_view.py` building states by hand: waiting (pending at top level, message outcome `waiting`, column `waiting`); sent (`Messaggio inviato`, name `Marta Rossi` although the call said `marta`, column `messages`); refused (`Messaggio non inviato` + `Hai scelto di non inviarlo.`, column `missed`); failed (`L'invio non è riuscito.` with details); steps of `current` listed; markup in a name shown as text.
- [ ] **Step 2:** FAIL. **Step 3:** implement. **Step 4:** suite passes.
- [ ] **Step 5:** Commit `iris-aex.10.4 web-approval: the page shows the Pending call and its outcome`.

### Task 5: [iris-aex.10.5] POST /api/decisions with its refusals

**Files:** Modify `iris/web/server.py`; Test `tests/test_web_server.py`.

**Interfaces:**
- Consumes: `LiveConversation.decide`, `NotOpen`, `page(state)` with `pending`.
- Produces: `POST /api/decisions`, body `{"conversation": str, "number": int, "approve": bool}` (strict, extra forbidden, like `_NewRequest`); 200 with the page state; `Closed` → 409 `{"error": "closed"}`; `NotOpen` → 409 `{"error": "not_open"}`; invalid body → 422 `{"error": "invalid"}`; Host/Origin checks as every POST (403 as today).

- [ ] **Step 1: Failing tests**: yes from the page's origin sends; yes from another origin and with no Origin → refused, `pending` still there, nothing sent; a `no` then a `yes` on the same number → the second is 409 `not_open`, and `GET /api/conversation` shows outcome `refused`; framing header present on the new route's answer.
- [ ] **Step 2:** FAIL. **Step 3:** implement. **Step 4:** suite passes.
- [ ] **Step 5:** Commit `iris-aex.10.5 web-approval: decisions route with its refusals`.

### Task 6: [iris-aex.10.6] Page command: Ctrl-C while a call waits, no terminal needed

**Files:** Modify `iris/web/__main__.py` or `iris/web/server.py` only if the tests show it is needed; Test `tests/test_web_command.py`.

**Interfaces:** Consumes the command as it is (`close()` already wakes the wait after Task 2).

- [ ] **Step 1: Tests** on the real command in another process (as the existing SIGINT tests, fake Provider asking for a message, standard input `/dev/null`): wait for `pending` via `GET /api/conversation`; SIGINT; exit code 0 within 5 s; effects printed list no message; no stack trace; nothing read from standard input (the question is in the page).
- [ ] **Step 2:** Run; fix only what fails. **Step 3:** suite passes.
- [ ] **Step 4:** Commit `iris-aex.10.6 web-approval: the page command ends while a call waits`.

### Task 7: [iris-aex.10.7] Demo: real question, answer by outcome, seventh request, budget

**Files:** Modify `iris/demo_pagina.py`, `README.md`, `CLAUDE.md` (the `iris.web` line: "critical calls asked in the page" in place of "critical calls denied"); Test `tests/test_demo_pagina.py`.

**Interfaces:**
- `REQUESTS` gets a seventh entry `"Salva la ricetta e scrivi a Marta"` (`_RECIPE_AND_MESSAGE`); one Turn with `save_note` and `send_message` to `Marta Rossi`, then a text that follows the outcome.
- The answer after `send_message` reads the last tool outcome: content of a send → `"Ho inviato il messaggio a Marta."`; `DENIED` → `"Non ho inviato il messaggio a Marta: hai scelto di non inviarlo."`; other error → `"Non sono riuscito a inviare il messaggio a Marta."`.
- `_BUDGET`: measure again (as the comment says, all orders of the seven requests pass 80% of it and twenty requests in a row restart nothing); update its comment and the docstring "once the seven requests are sent".

- [ ] **Step 1: Failing tests** through the server (TestClient, `pause=0`): message with yes → `Messaggio inviato` + the yes sentence; with no → the no sentence (spec scenario "Demo answer follows the decision"); the seventh request shows the note step while the message waits; the existing summary tests parametrised over seven requests.
- [ ] **Step 2:** FAIL. **Step 3:** implement and measure the budget with a throwaway script (not committed), choose the value in the middle of the safe band. **Step 4:** suite passes.
- [ ] **Step 5:** Commit `iris-aex.10.7 web-approval: the demo asks before its message`.

### Task 8: [iris-aex.10.8] Page: waiting box, decision, held-back box, title and announcement

**Files:** Modify `iris/web/static/index.html`, `iris/web/static/app.js`, `iris/web/static/style.css`; Test `tests/test_web_static.py` (existing static-file test: no outside address, no `innerHTML`).

**Interfaces:** Consumes the JSON of Task 4 and the route of Task 5.
- The `unsent` template becomes a `message` template drawn from `exchange.messages`: yellow while `outcome == "waiting"` with `Invio questo messaggio?`, `A` name, `Su` channel and address, the text, buttons `pending.button` and `Non inviare`; grey otherwise with `title`, `why`, recipient and text, `Dettagli` folded when `details`. Remove the sentence `Da questa pagina non è ancora possibile approvare gli invii.`
- A button sends `POST /api/decisions` with the state's `id`, the message's `number` and `approve`; while it is in flight both buttons are disabled; a 409 `not_open` or `closed` → redraw from the state (no error banner).
- While `pending`: the box keeps its text and cursor, its placeholder/notice says `Prima decidi sul messaggio in attesa`, Enter and `Chiedi` do not send; `document.title = "Aspetta te · IRIS"`, back to `IRIS` once `pending` is null; announce `Messaggio a <nome>: aspetta la tua decisione` once per number in the polite live region; the focus never moves by itself.
- Column: `waiting` drawn first, yellow, leading to its exchange like the other items.

- [ ] **Step 1:** Update the static test if it names the removed sentence; add an assertion that `app.js` uses no `innerHTML` still holds.
- [ ] **Step 2:** Implement.
- [ ] **Step 3:** Check by hand with Playwright on the demo (`.venv/bin/python -m iris.demo_pagina --port 8711`; scripts can reuse `/home/pc/source/repos/iris/iris-orch/.worktrees/web-conversation/qa-ui/lib.mjs` with `APP` pointing to this worktree): desktop 1280 and two tabs: approve from one, the other shows `Messaggio inviato`; deny; the title; compare with `docs/prototypes/conversation-screen/1-approval-desktop.png`. Report the screenshots taken under the scratchpad.
- [ ] **Step 4:** Suite passes. **Step 5:** Commit `iris-aex.10.8 web-approval: the page asks before a message`.

### Task 9: [iris-aex.10.9] Page: confirmation line, Aspetta te in the sheet, keyboard

**Files:** Modify `iris/web/static/index.html`, `app.js`, `style.css`.

**Interfaces:** Consumes Task 8.
- The confirmation of a new Conversation shows, only while `pending`, the line `Il messaggio a <nome> in attesa non verrà inviato.` under the existing sentence.
- On a narrow screen `Aspetta te` is first in the sheet, and the bar above the box says it (e.g. `Aspetta te · 1 cosa fatta`); choosing it closes the sheet and brings the question into view.
- `Invia a <nome>` and `Non inviare` are reachable with Tab and work with Enter and Space; `Annulla` keeps everything.

- [ ] **Step 1:** Implement. **Step 2:** Check by hand with Playwright at 390 px and keyboard only: the confirmation line, `Annulla`, the sheet, a decision with the keyboard; compare with `docs/prototypes/conversation-screen/1-approval-mobile.png` and the sketch in design.md.
- [ ] **Step 3:** Suite passes. **Step 4:** Commit `iris-aex.10.9 web-approval: confirmation, sheet and keyboard while a call waits`.
