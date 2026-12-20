# Tasks

## 1. app: ground

- [x] 1.1 [app] Add `fastapi` and `uvicorn` to the dependencies and `httpx2` to the development ones, the package `iris/web/` with `static/` declared as package data, and the font Schibsted Grotesk with its licence file; update the dependency rule in `CLAUDE.md` (ADR-0009); verify that the suite passes in a fresh environment and that an installed (not editable) package holds the static files
- [x] 1.2 [app] In `iris/tools/send_message.py` take the search of the recipient out into `find_recipient(store, to, channel)`, used by the preview and by the Tool; verify with the unchanged tests of the Tool and a unit test of the function

## 2. app: the live Conversation

- [x] 2.1 [app] Add `iris/live_conversation.py` with `state`, `ask` and `on_run`: wiring, one thread per Run, exchanges updated at each Turn, Runs kept, Protected requests, faults, notices of compaction and Restart, messages not sent; verify with unit tests in `tests/test_live_conversation.py`, with an immediate `spawn` and with real threads
  Depends on: 1.2
  Covers: Conversation on a page / Second request builds on the first in the page
  Covers: Conversation on a page / Marks of the chat are plain text
  Covers: The server holds the Conversation / No page open
  Covers: One request at a time / Second request while working
  Covers: Progress of a Run in the page / Steps as they end
  Covers: Critical calls in the page / Rest of the request
  Covers: Messages to keep in mind / Marked request
  Covers: Errors outside a Run record / Unexpected fault
  Covers: Conversation of several runs / Second request sees the first
  Covers: Conversation of several runs / Answer written by the program
- [x] 2.2 [app] Add `restart` and `close`, the ids and the abandoning of a Run, summaries included; verify with unit tests that hold the Provider on an event: no Tool run, no further request, no line printed and no change of the state after a late answer
  Depends on: 2.1
  Covers: New Conversation / Start again
  Covers: New Conversation / Start again while IRIS works
  Covers: Actions on a Conversation no longer open / Page left behind

## 3. app: what the page says

- [x] 3.1 [app] Add `iris/web/texts.py` and, in `iris/web/view.py`, the exchanges as the page shows them: steps, answers, stops, faults, notices, messages not sent, with invisible characters replaced; verify with unit tests in `tests/test_web_view.py`, one for each Stop reason and kind of error
  Depends on: 2.1
  Covers: Steps of a request / Search saved in a note
  Covers: Steps of a request / Failed step
  Covers: Steps of a request / Tool without a sentence
  Covers: Critical calls in the page / Message prepared and not sent
  Covers: Stops explained in Italian / Turn limit
  Covers: Stops explained in Italian / Context too large
  Covers: Answers cut short or missing / Incomplete answer
  Covers: Answers cut short or missing / No text
  Covers: Summaries and Restarts in the page / Summary during a request
  Covers: Summaries and Restarts in the page / Restart during a request
  Covers: Text is never code / Direction characters in a message
- [x] 3.2 [app] Add to the view the column: notes, reminders with Italian dates, messages, what was not done, each with its request; verify with unit tests, the seed data left out included
  Depends on: 3.1
  Covers: What came of the Conversation / Note and reminder listed
  Covers: What came of the Conversation / Failure put right

## 4. app: the server and its commands

- [x] 4.1 [app] Add `iris/web/server.py`: the routes of design.md and the protection in front of them; verify with tests in `tests/test_web_server.py` on every route, static files and refusals included
  Depends on: 2.2, 3.2
  Covers: Conversation on a page / Blank request
  Covers: Stops explained in Italian / Model unreachable
  Covers: Errors outside a Run record / Missing credentials in the page
  Covers: Only from this computer / Another name for the same address
  Covers: Only from its own page / Another site
  Covers: Only from its own page / Origin not declared
  Covers: Only from its own page / Page framed
- [x] 4.2 [app] Add the command `iris/web/__main__.py`: options, start errors, socket on the loopback address, what is printed, the end with the effects; document it in `README.md` and `CLAUDE.md`, with who can use the page; verify with tests in `tests/test_web_command.py`, some on the real command in another process with a fake Provider, interrupted with SIGINT
  Depends on: 4.1
  Covers: Serve the page / Address printed
  Covers: Options of the page command / Another port
  Covers: Options of the page command / Limits from the command line
  Covers: Errors at the start of the page command / Port in use
  Covers: Errors at the start of the page command / Missing key
  Covers: Errors at the start of the page command / Invalid port
  Covers: Errors at the start of the page command / Sign-in missing at the first request
  Covers: What the page command prints / Quiet by default
  Covers: What the page command prints / Verbose
  Covers: End of the page command / Effects at the end of the page
  Covers: End of the page command / Interrupted while IRIS works
  Covers: Only from this computer / Not on the network
- [x] 4.3 [app] Add `iris/demo_pagina.py`, the page on a simulated model that shows every situation of its requirement, and document it in `README.md` and `CLAUDE.md`; verify with tests in `tests/test_demo_pagina.py` that send each suggested request through the server
  Depends on: 4.2
  Covers: Page demo without a key / Demo without credentials

## 5. app: the page

- [x] 5.1 [app] Add the page with the Conversation: the look of the prototype's variant D, box with `Tieni a mente`, examples, steps that fold, notices, box of the message not sent, updates every second without losing what the person is doing, refusals and server that does not answer; verify with a test on the static files (no address outside, no `innerHTML`) and by hand in a browser on the demo
  Depends on: 4.3
  Covers: Conversation on a page / Empty Conversation
  Covers: The server holds the Conversation / Page reloaded during a Run
  Covers: The server holds the Conversation / Two pages
  Covers: Steps of a request / Unfolded steps stay so
  Covers: Text is never code / Markup in an answer
  Covers: Nothing from outside / Without a network
  Covers: Server that does not answer / Server stopped and started again
- [x] 5.2 [app] Add to the page the column, its sheet on a narrow screen, the way from an item to its request, the new Conversation with its confirmation, and the use with the keyboard alone; verify by hand in a browser on the demo at 1280 and 390 pixels, against the screenshots of `docs/prototypes/conversation-screen/` and the sketch in design.md
  Depends on: 5.1
  Covers: What came of the Conversation / From an item to its request
  Covers: New Conversation / Confirmation refused
  Covers: Narrow screens and keyboard / Phone width
  Covers: Narrow screens and keyboard / Keyboard only
