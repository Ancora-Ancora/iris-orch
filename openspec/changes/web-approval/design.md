# Design

## Context

`web-conversation` left the seam for this change in `iris/live_conversation.py`: each `_Conversation` builds `ApprovalGate(registry, deny_all)`, runs each request in a daemon thread, and replaces an immutable `ConversationState` under a lock; denied messages reach the state as `Exchange.unsent`, rebuilt from the Turn by `_unsent`. `on_turn` fires only when a Turn ends. The `TurnController` is shared by every Conversation of a server and measures time as `clock() - run.started_at`. ADR-0008 (amended in the grill) settles who may approve and what is a doubt; the notes of epic `iris-aex.10` carry the grill's decisions and the final review of `web-conversation`, whose points (1) to (7) this design answers.

## Goals / Non-Goals

**Goals:**
- The Run's thread waits for the person without holding the state lock, and wakes with a denial on `restart` and `close`.
- The behaviour of the loop (`iris/harness/*`, where only a docstring of `tool_turn.py` changes), `ApprovalGate`, `ask_on_terminal`, the registry and `iris.chat` does not change; the course's `request(call) -> bool` stays.
- A Run record keeps wall-clock times: only the check of the time limit leaves the waits out.

**Non-Goals:**
- A structured effect for critical tools other than `send_message`: none exists.
- A channel other than the page, and a subscription for it: the state is read, as today.

## Decisions

**A gate of its own, not an `ask` adapter.** `_PageGate(ApprovalGate)` overrides `request(call)`: it has the call itself and hands it to the `LiveConversation`, which resolves the Contact and the text with `send_message.effect`, the same source the sending uses, and puts the Pending call in the state. Through `ApprovalGate(registry, ask)` the `ask` would get only the preview text, and the call would have to be guessed from the `preview` made just before (designs A and C). A call whose effect cannot be resolved is denied, as `request` does today on any error of the preview.

**One private object holds the wait.** `_Pending` per Pending call: its number, an `Event` and the answer. `decide` sets it under the state lock after checking Conversation, number and that it is still open; `restart` and `close` mark the Conversation abandoned and set the `Event` under the same lock: an answer after them is refused, and a yes given just before them, that the Run has not yet read, becomes a denial. On waking, the gate reads the answer and `abandoned` under the lock and returns yes only for a yes on a Conversation still open: a yes for a Pending call already closed never sends. It never raises: `_Abandoned` comes at the next provider call, at `on_turn`, or from `_Watched.execute`, which refuses a later call of an abandoned Turn. Later critical calls of an abandoned Turn are denied without being shown.

**Numbers from the `LiveConversation`.** One counter for the whole server, increased under the lock: a number never repeats across new Conversations, so an answer left behind cannot match (review note 2: never the model's call id).

**`Asked` in place of `Unsent`.** Every critical message put to the person is one `Asked` in its exchange: number, Turn, position in the Turn, the Contact's name, channel and address, the stripped text, and the answer (`WAITING`, `YES`, `NO`). The view tells the three outcomes from the answer and the step's status (YES and done: sent; NO: not sent by choice; YES and failed: approved and failed); a YES with no step yet is a message being sent (`Invio in corso`, no buttons). In the column every `Asked` not sent is listed among what was not done, whatever later call of `send_message` succeeds in the same request: each one was a decision of its own, to its own recipient. The rule that hides a failure put right stays for the other Tools and for a `send_message` never put to the person. The name of a message sent now comes from the Contact (review note 6). `ConversationState.pending` gives the `Asked` still waiting, if any.

**Steps of the Turn in progress.** The `_Conversation` wraps the registry it builds in a `_Watched` registry with the same methods, which appends each outcome of `check` refusals and `execute` to `Exchange.current` at once, and the gate appends its denials; `on_turn` moves them into `turns` and empties `current` (review note 3). The position of a call is counted from the calls seen in the Turn, which holds because `handle_calls` goes through every call in order.

**A controller per Conversation that pauses.** `_PausingController(TurnController)`, built per `_Conversation` with the shared limits and clock, overrides `check_budget` to move `run.started_at` forward by the waits of the current Run before checking (review note 5). A wait is timed from just before the call is shown, so an answer given at once is left out too. Started and ended times of the Run record stay wall-clock, unlike a clock that leaves the waits out, which would shift `ended_at`.

**One route.** `POST /api/decisions` with `{conversation, number, approve}` calls `decide` and answers with the state; `Closed` and the new `NotOpen` become refusals with their own code, as `Busy` and `Closed` do today. The Host and Origin checks already apply to every POST.

**The page.** `view.py` renders the waiting box from `pending`, the grey outcomes from `asked`, and `Aspetta te` on top of the column; `app.js` sets the title and the announcement when `pending` appears, sends the decision with its number, and adds the line to the confirmation while a call waits. The sentence fixed in `index.html` for every denial goes (review note 4).

**A message is held before it can be answered.** For one second (`NOTICING` in `app.js`) both answers are disabled, and look so, when a Pending call first appears, when the sheet closes and when the confirmation closes: a second click or tap meant for something else can fall on them, and nobody has read the message yet. The sheet closes also by itself when the page gets wider than the 760 px of `style.css` (a phone rotated, a window widened), where it would uncover the message with no action on it; turned back, the phone shows it closed. The number check cannot catch it, because the second click carries the number of the new message. The hold lives in the page only: the server cannot tell an answer given by mistake. Rejected: ignoring a click with `event.detail > 1`, which misses a slower second click.

**The demo.** The message request asks for real; its simulated final answer reads the outcome in the last tool result. A seventh suggested request, `Salva la ricetta e scrivi a Marta`, asks for the note and the message in the same Turn. `_BUDGET` is measured again over the seven requests in any order, as it was for six.

## Contract

N/A - no dependent repos touched.

## UI

- `/` the Pending call in the thread - roles: the person at the computer - states: waiting box with `Invia a <nome>` and `Non inviare`, box for a new request held back (`Prima decidi sul messaggio in attesa`), two Pending calls of one Turn one after the other, answer refused because already decided, answers held for one second (sketch below), tab title `Aspetta te · IRIS` - viewports: desktop, mobile
  preview: prototype docs/prototypes/conversation-screen.md
- `/` the column with `Aspetta te` (on a phone, in the sheet and its bar) - roles: the person at the computer - states: `Aspetta te` on top, then `Messaggi inviati` or `Non fatto` once decided - viewports: desktop, mobile
  preview: prototype docs/prototypes/conversation-screen.md
- `/` the box after the decision, and the confirmation of a new Conversation - roles: the person at the computer - states: sent, not sent by choice, approved and failed with `Dettagli`, confirmation with the line about the message waiting - viewports: desktop, mobile
  preview: sketch accepted

```
DOPO "Invia a Marta" (grigio)
+--------------------------------------------+
| Messaggio inviato                          |
| A   Marta Rossi                            |
| Su  telegram, @marta_rossi                 |
| Arrivo alle 8.                             |
+--------------------------------------------+
colonna: Messaggi inviati [ Marta Rossi / Arrivo alle 8. ]

DOPO "Non inviare" (grigio)
+--------------------------------------------+
| Messaggio non inviato                      |
| Hai scelto di non inviarlo.                |
| A ... / Su ... / testo                     |
+--------------------------------------------+
colonna: Non fatto [- Messaggio a Marta Rossi -]

APPROVATO MA L'INVIO FALLISCE (grigio)
| Messaggio non inviato                      |
| L'invio non è riuscito.   > Dettagli       |
colonna: Non fatto

RISPOSTE BLOCCATE (messaggio appena comparso o appena scoperto)
| Invio questo messaggio?                    |
| A   Luca Bianchi  ...  testo               |
| [ Invia a Luca ]  [ Non inviare ]          |  <- grigi per 1 secondo, poi attivi

Nuova conversazione, mentre un messaggio aspetta:
  Ricominciare da zero? Messaggi, note e promemoria di questa
  conversazione andranno persi.
  Il messaggio a Marta Rossi in attesa non verrà inviato.
                                   [Ricomincia]  [Annulla]
```

The model's answer follows the box, as today.

## Module design

### iris/live_conversation (the Pending call)

- **Interface** (added to the one of `web-conversation`):
  - `decide(conversation: str, number: int, *, approve: bool) -> None`: decides the Pending call with that number. `Closed` for another Conversation or after `close`; `NotOpen` for a number that is not waiting (already decided, unknown, of an earlier Conversation). Nothing changes on either. The state shows the decision before it returns. Any thread.
  - `ConversationState.pending -> Asked | None`; `Exchange.asked: tuple[Asked, ...]` (replaces `unsent`); `Exchange.current: tuple[Outcome, ...]`, the outcomes of the Turn in progress, emptied when the Turn ends. `Asked(number, turn, position, name, channel, address, text, answer)`, `answer` one of `WAITING`, `YES`, `NO`.
  - Invariants: at most one Pending call, only while `working`; a Pending call and every outcome before it in its Turn appear in the same state; numbers only grow for the life of the `LiveConversation`; `restart` and `close` deny a Pending call and wake its Run, which sends no further request.
- **Seam**: the `LiveConversation` interface toward the server and the view, as in `web-conversation`; inside, `ApprovalGate` is the seam to the person, with `ask_on_terminal` and `deny_all` (terminal commands) and `_PageGate` (the page) as its adapters. `_Pending`, `_Watched` and `_PausingController` are private, one adapter each, tested through `LiveConversation` with real threads, a scripted Provider and a fake clock.
- **Rejected**:
  - A: the same interface with an `ask` adapter that takes the call from the `preview` made just before it: it depends on the order of two calls inside `ApprovalGate.request`.
  - B: an `ApprovalBoard` independent of the channel in `iris/gates/pending.py`, effects per tool and an `on_change` subscription: surface for channels and tools that do not exist; one adapter each.
  - C: as A, with a test pinning the order: the coupling stays.
  - A clock that leaves the waits out: it shifts the ended time of every Run record.
- **Callers**: `iris/web/server.py` and `iris/web/view.py`, `iris/demo_pagina.py`; a later channel such as Telegram, which would answer with `decide` too.

## Risks / Trade-offs

- [A yes and `close` meet: `close` takes its snapshot of the Mock store while the approved message is being sent] → `close` and the gate's waking use the same lock, and a yes read after `close` is a denial. The sending itself happens outside the lock: a message approved just before `close` may be sent after the snapshot and be missing from the final list. Accepted: the window is short, and `_Watched.execute` narrows it by refusing a call of an abandoned Conversation.
- [`_Watched` repeats the registry's methods by hand, and a method added to `ToolRegistry` later would miss the record] → a test checks that every public method of `ToolRegistry` is on `_Watched`.
- [Positions counted outside the loop are wrong if `handle_calls` ever runs calls in parallel] → a test with three calls in one Turn, the second critical, pins the positions.
- [Replacing `unsent` with `asked` touches the view and its tests] → done in the same task as the view's outcomes.
- [A Pending call waits for ever on a server left running] → by decision (grill item 2): nothing is sent meanwhile, and Ctrl-C denies.
- [While the answers are held, Tab goes past the two disabled buttons] → accepted: it lasts one second, and the focus is not moved.
- [The flaky pty test `iris-5x6`] → unrelated; known and filed.
