# Tasks

## 1. app: what is kept

- [x] 1.1 [app] Write `iris/schemas/memory.py`, `iris/harness/database.py` and `iris/harness/memory.py`: Memories, Recall, Profile, Owners; verify with unit tests in `tests/test_memory.py`, files in a temporary folder and a second connection included
  Covers: Memories kept across Conversations / Memory complete (AC2)
  Covers: Memories kept across Conversations / Empty field refused
  Covers: Memories kept across Conversations / After a restart (AC1)
  Covers: Recall of Memories / At most as many as asked (AC3)
  Covers: Recall of Memories / Recent before old (AC4)
  Covers: Recall of Memories / More relevant before recent
  Covers: Recall of Memories / Nothing relevant
  Covers: Profile of the person / One preference changed (AC10)
  Covers: Profile of the person / Fact already there (AC10)
  Covers: Profile of the person / Unknown field (AC10)
  Covers: Profile of the person / Profile full
  Covers: Each Owner's data apart / Two Owners (AC7)
  Covers: Each Owner's data apart / Limit applied to the Owner's only (AC7)
  Covers: Each Owner's data apart / Profile of someone else (AC7)
  Covers: Memory readable from outside / Read with a client (AC5)
  Covers: Memory readable from outside / Write that fails
  Covers: Memory readable from outside / Two programs at once
- [x] 1.2 [app] Write `iris/mock_backend/sqlite_store.py`; verify by running the tests of the store on both stores and with `tests/test_sqlite_store.py`
  Depends on: 1.1
  Covers: Kept store / Note after a restart (AC11)
  Covers: Kept store / Stores of two Owners (AC11)
  Covers: Kept store / Same rules
  Covers: Local only / Separate stores

## 2. app: IRIS uses it

- [x] 2.1 [app] Connect `recall`, add `remember` and `update_profile`, put the Profile in every request, update `SOUL.md`; verify with unit tests of the Tools, the context manager and the loop with a fake provider
  Depends on: 1.1
  Covers: Initial tools / Risk levels match the effects (AC2)
  Covers: Initial tools / Reading tool only in the agent loop
  Covers: Recall reads the memory / Real results (AC6)
  Covers: Recall reads the memory / Nothing found by recall
  Covers: Writing the memory / Memory written by the model
  Covers: Writing the memory / Owner not in the schema (AC10)
  Covers: Writing the memory / Change with nothing in it
  Covers: Profile in every request / Profile at the first request (AC9)
  Covers: Profile in every request / Profile changed during a Run
  Covers: Profile in every request / Profile after a summary or a Restart
  Covers: Stable prefix / Prefix identical in consecutive requests (AC12)
  Covers: Stable prefix / Date with the request
  Covers: Personal-mode identity / SOUL.md declares its current limits
  Covers: Personal-mode identity / SOUL.md holds with and without tools
  Covers: Personal-mode identity / SOUL.md for tasks of several steps
  Covers: Personal-mode identity / SOUL.md for a long conversation
  Covers: Personal-mode identity / SOUL.md says what to remember
- [x] 2.2 [app] Read `IRIS_DB` and `IRIS_USER`; make `iris.chat`, `iris.web` and `iris.agent_hello` keep, with their effects and `/memory`; write `iris/demo_memoria.py` and the live test; update `README.md`, `.env.example`, `.gitignore`; verify with tests that run the commands twice as separate programs
  Depends on: 1.2, 2.1
  Covers: Where the memory is / Defaults of the memory
  Covers: Where the memory is / File that is not a memory
  Covers: Chat with IRIS / Second request builds on the first
  Covers: Chat with IRIS / Chat goes on after an error
  Covers: Chat with IRIS / Input that is not a terminal
  Covers: Marks and commands of the chat / Protected message
  Covers: Marks and commands of the chat / Measures on request
  Covers: Marks and commands of the chat / Unknown command
  Covers: Marks and commands of the chat / Memory on request
  Covers: Commands that keep / Two programs (AC1, AC9)
  Covers: End of the page command / Effects at the end of the page
  Covers: End of the page command / Interrupted while IRIS works
  Covers: End of the page command / Effects of an earlier Conversation
  Covers: Commands that keep / Effects that are kept
  Covers: Memory demo without a key / Three Conversations
  Covers: Memory demo without a key / Two Owners in the demo
  Covers: Live run across Conversations / Preference told and used (AC1, AC9)

## 3. app: the page

- [x] 3.1 [app] Keep store and memory across the Conversations of the page, list what came before, add the view `Memoria` and its steps in Italian; verify with unit tests of the view, the server and the static files, and with Playwright on the demo at 1440 and 390 pixels
  Depends on: 2.2
  Covers: The server holds the Conversation / Page reloaded during a Run
  Covers: The server holds the Conversation / Two pages
  Covers: The server holds the Conversation / No page open
  Covers: New Conversation / Start again
  Covers: New Conversation / Start again while IRIS works
  Covers: New Conversation / Start again while a call waits
  Covers: New Conversation / Confirmation refused
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Views of the page / Unknown address
  Covers: Outbox in the page / Message failed, another one sent
  Covers: Outbox in the page / No messages
  Covers: Records in the page / Note and reminder listed
  Covers: Records in the page / Failure put right
  Covers: Records in the page / From an item to its request
  Covers: Records in the page / Note of an earlier Conversation
  Covers: Memory in the page / What IRIS knows
  Covers: Memory in the page / Written while the page is open
  Covers: Memory in the page / Nothing known yet
