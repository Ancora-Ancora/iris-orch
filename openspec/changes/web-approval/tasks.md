# Tasks

## 1. app: the Pending call in the live Conversation

- [ ] 1.1 [app] In `iris/live_conversation.py` wrap the registry each `_Conversation` builds in `_Watched`, which records every outcome of `check` and `execute` in `Exchange.current` at once; `on_turn` moves them into `turns`; verify with unit tests in `tests/test_live_conversation.py` (a Turn with a note and a slow second call shows the note before the Turn ends) and a test that every public method of `ToolRegistry` is on `_Watched`
  Covers: Progress of a Run in the page / Steps as they end
  Covers: Progress of a Run in the page / Step before the end of its Turn
  Covers: Critical calls in the page / Rest of the request
- [ ] 1.2 [app] Add `_PageGate` in place of `ApprovalGate(registry, deny_all)`, `_Question`, the server-wide numbers, `decide(conversation, number, *, approve)` with `NotOpen`, `Asked` in place of `Unsent`, `ConversationState.pending`, and the wake-up with a denial on `restart` and `close`; verify with unit tests using real threads and a scripted Provider: yes sends one message, no denies, a second answer and one after a new Conversation are refused and change nothing, two critical calls of one Turn are asked one at a time, a Pending call survives any number of `state()` reads, `restart` and `close` wake the Run with no further request and no message; the terminal gate's tests stay unchanged and green
  Depends on: 1.1
  Covers: Approval in the page / Yes in the page (ADR-0008)
  Covers: Approval in the page / No in the page
  Covers: No approval without a terminal / Yes from a pipe
  Covers: No approval without a terminal / Question nobody can see
  Covers: Critical calls in the page / Message prepared and not sent
  Covers: A Pending call waits for the person / Page reloaded while a call waits (ADR-0008)
  Covers: Answering a Pending call / Two pages answer
  Covers: Answering a Pending call / Yes after a new Conversation
  Covers: Several critical calls in one Turn / Two messages
  Covers: New Conversation / Start again
  Covers: New Conversation / Start again while IRIS works
  Covers: New Conversation / Start again while a call waits
- [ ] 1.3 [app] Add `_PausingController`, one per `_Conversation`, that leaves the waits of the current Run out of the time limit while the Run record keeps wall-clock times; verify with a unit test on a fake clock: a limit of 60 seconds, a decision after 5 simulated minutes, the Run completes and its `ended_at` is the clock's
  Depends on: 1.2
  Covers: Waiting outside the time limit / Long decision

## 2. app: what the page says

- [ ] 2.1 [app] In `iris/web/view.py` and `iris/web/texts.py` show the Pending call (`Invio questo messaggio?`, name from the Contact, channel, address, text, `Invia a <nome>`, `Non inviare`, its number), the three outcomes from `Asked` and the step's status, `Aspetta te` on top of the column then `Messaggi inviati` or `Non fatto`, and the steps of `current`; drop the sentence that sending cannot be approved from the page; verify with unit tests in `tests/test_web_view.py`
  Depends on: 1.2
  Covers: What came of the Conversation / Note and reminder listed
  Covers: What came of the Conversation / Failure put right
  Covers: What came of the Conversation / Message failed, another one sent
  Covers: What came of the Conversation / From an item to its request
  Covers: Message being sent / Outcome not known yet
  Covers: Outcome of a message in the page / Message sent
  Covers: Outcome of a message in the page / Message not sent by choice
  Covers: Outcome of a message in the page / Approved and failed

## 3. app: the server, the command and the demo

- [ ] 3.1 [app] Add `POST /api/decisions` (`{conversation, number, approve}`) to `iris/web/server.py`, with `NotOpen` and `Closed` as refusals of their own and the checks of Host and Origin; verify with tests in `tests/test_web_server.py`: a yes from another origin or with none is refused and the call still waits, a second answer is refused with the real outcome in the state
  Depends on: 1.2, 2.1
  Covers: Only from its own page / Another site
  Covers: Only from its own page / Another site approves
  Covers: Only from its own page / Origin not declared
  Covers: Only from its own page / Page framed
- [ ] 3.2 [app] Make the page command end within a few seconds on Ctrl-C while a call waits, with the message not sent, exit code 0 and no further request; and serve the page with standard input not a terminal; verify with tests in `tests/test_web_command.py` on the real command in another process with a fake Provider
  Depends on: 3.1
  Covers: A Pending call waits for the person / Server ended while a call waits
  Covers: No approval without a terminal / Page server not at a terminal
- [ ] 3.3 [app] In `iris/demo_pagina.py` make the message request ask for real with a simulated answer that follows the outcome, add `Salva la ricetta e scrivi a Marta` (note and message in one Turn), measure `_BUDGET` again over the seven requests in any order and twenty in a row, and update `README.md`; verify with tests in `tests/test_demo_pagina.py` through the server, deciding yes and no
  Depends on: 3.1
  Covers: Page demo without a key / Demo without credentials
  Covers: Page demo without a key / Demo answer follows the decision

## 4. app: the page

- [ ] 4.1 [app] In `iris/web/static/` show the waiting box in the thread, send the decision with its number, show the real outcome when an answer is refused, hold back the box for a new request with `Prima decidi sul messaggio in attesa` keeping its text and cursor, lead from `Aspetta te` to the question, set the title `Aspetta te · IRIS` and announce the Pending call once without moving the focus; verify with the static files test and by hand in a browser on the demo, two tabs included, against `docs/prototypes/conversation-screen/1-approval-*.png`
  Depends on: 3.3
  Covers: Answering a Pending call / Yes after a new Conversation
  Covers: Time to see a message before answering it / Double click on a yes
  Covers: Time to see a message before answering it / Answers available again
  Covers: Critical calls in the page / From the column to the question
  Covers: One request at a time / Second request while working
  Covers: One request at a time / Request while a call waits
  Covers: Telling that IRIS waits / Title while waiting
  Covers: Telling that IRIS waits / Writing while a call starts to wait
- [ ] 4.2 [app] Add the line about the message waiting to the confirmation of a new Conversation, `Aspetta te` in the sheet and its bar on a narrow screen, and the decision with the keyboard alone; verify by hand in a browser on the demo at 1280 and 390 pixels, against the sketch in design.md
  Depends on: 4.1
  Covers: New Conversation / Start again while a call waits
  Covers: New Conversation / Confirmation refused
  Covers: Time to see a message before answering it / Double tap on what covers the message
