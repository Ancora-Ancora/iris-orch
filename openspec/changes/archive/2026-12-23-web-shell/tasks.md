# Tasks

## 1. app: what the page says

- [x] 1.1 [app] In `iris/web/view.py` replace `column` with `waiting`, `records` and `outbox`, and in `iris/web/texts.py` reword the sentences about the Context's Archive and drop the summary of things done; verify with unit tests in `tests/test_web_view.py` and `tests/test_web_server.py`
  Covers: Outbox in the page / Message failed, another one sent
  Covers: Records in the page / Note and reminder listed
  Covers: Records in the page / Failure put right
  Covers: Summaries and Restarts in the page / Summary during a request
  Covers: Summaries and Restarts in the page / Restart during a request

## 2. app: the shell and the views

- [x] 2.1 [app] Write the shell: menu, four view sections, icons and header in `index.html`, both themes and the drawer in `style.css`, `shell.js` with `openShell`, `showView`, `currentView`, and `theme.js` in the head; remove the bundled font; verify with tests in `tests/test_web_static.py` (entries in order, which are available, sentence of the others, contrast of the colours of both themes computed from `style.css`, nothing the policy refuses) and a Playwright script on the demo for views, Back, drawer, Tab order, theme and storage
  Covers: Menu of the page / Menu closed and opened
  Covers: Menu of the page / View being shown
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Unknown address
  Covers: Theme / Theme of the system
  Covers: Theme / Theme chosen
  Covers: Kept in the browser / What is kept
  Covers: Kept in the browser / Browser that keeps nothing
- [x] 2.2 [app] In `app.js` draw the three views from the new state, the badge and the marked button, the title of the Conversation, the item that leads to its request, the hold when the message is uncovered, and the new Conversation with nothing to lose; update `README.md` and `CLAUDE.md`; verify with tests in `tests/test_web_static.py` and a Playwright script on the demo, wide and 390 pixels, that goes through every scenario below
  Depends on: 1.1, 2.1
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Open Conversation in the menu / Back from another view
  Covers: Open Conversation in the menu / Empty Conversation in the menu
  Covers: Calls waiting for the person / Nothing waits
  Covers: Calls waiting for the person / Menu closed while a call waits
  Covers: Outbox in the page / No messages
  Covers: Records in the page / From an item to its request
  Covers: New Conversation with nothing to lose / Nothing to lose
  Covers: Critical calls asked in the thread / Message prepared and not sent
  Covers: Critical calls asked in the thread / Rest of the request
  Covers: Critical calls asked in the thread / From the menu to the question
  Covers: Narrow screens and keyboard / Phone width
  Covers: Narrow screens and keyboard / Keyboard only
  Covers: Time to see a message before answering it / Double click on a yes
  Covers: Time to see a message before answering it / Double tap on what covers the message
  Covers: Time to see a message before answering it / Answers available again
  Covers: Outcome of a message in the page / Message sent
  Covers: Outcome of a message in the page / Message not sent by choice
  Covers: Outcome of a message in the page / Approved and failed
