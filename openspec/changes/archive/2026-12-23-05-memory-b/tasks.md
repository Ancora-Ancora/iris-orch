# Tasks

## 1. app: the Checkpoint

- [x] 1.1 [app] Write `iris/harness/state_manager.py`, `SessionState` in `iris/schemas/memory.py`, the two tables, and let `ContextArchive` be saved and restored; verify with `tests/test_state_manager.py`, two Owners and a file reopened included
  Covers: Checkpoint of a Conversation / After a restart (AC8)
  Covers: Checkpoint of a Conversation / Conversation never saved
  Covers: Checkpoint of a Conversation / Save that fails
  Covers: Checkpoint of a Conversation / Readable from outside
  Covers: Each Owner's Conversations apart / Same identifier (AC7)
- [x] 1.2 [app] Add `conversation()` and `resume()` to `ContextManager`, and the reading of references in `iris/harness/compaction.py`; verify with unit tests that compare a Conversation resumed with the same one never interrupted
  Depends on: 1.1
  Covers: Conversation taken up again / Next request after a resume
  Covers: Conversation taken up again / Smaller budget
  Covers: Conversation taken up again / Summary summarised again
  Covers: Nothing passes to a new Conversation / New one after a saved one (AC8)

## 2. app: the terminal

- [x] 2.1 [app] Write `iris/saved.py` (the record of what the person saw), the commands of `iris/chat.py` and the scenario `ripresa` of `iris/demo_memoria.py`; update `README.md` and `CLAUDE.md`; verify with tests that run two chats on one file
  Depends on: 1.2
  Covers: Save and resume in the chat / Saved and resumed by another program (AC8)
  Covers: Save and resume in the chat / Not asked, not saved
  Covers: Save and resume in the chat / Name of another Conversation
  Covers: Save and resume in the chat / Unknown name to resume
  Covers: Save and resume in the chat / Nothing to save under
  Covers: Marks and commands of the chat / Protected message
  Covers: Marks and commands of the chat / Measures on request
  Covers: Marks and commands of the chat / Unknown command
  Covers: Marks and commands of the chat / Memory on request
  Covers: Options of the chat / Tight budget
  Covers: Options of the chat / Measures after every answer
  Covers: Memory demo without a key / Three Conversations
  Covers: Memory demo without a key / Two Owners in the demo
  Covers: Memory demo without a key / Resume in the demo

## 3. app: the page

- [x] 3.1 [app] Save after each Run and open a saved Conversation in `iris/live_conversation.py`; serve it and draw the menu, the notices and the confirmation; verify with tests of the server and of the view, and with scripts in the browser at 1440 and 390 px
  Depends on: 2.1
  Covers: The page saves by itself / Found again after the server
  Covers: The page saves by itself / Save that fails in the page
  Covers: Saved Conversations in the menu / Going on with a saved one (AC8)
  Covers: Saved Conversations in the menu / Records of the one taken up again
  Covers: Saved Conversations in the menu / Saved one that is no longer there
  Covers: Saved Conversations in the menu / Saved one chosen during a Run
  Covers: New Conversation / Start again
  Covers: New Conversation / Start again while IRIS works
  Covers: New Conversation / Start again while a call waits
  Covers: New Conversation / Confirmation refused
  Covers: New Conversation / Leaving one that could not be saved
  Covers: The server holds the Conversation / Page reloaded during a Run
  Covers: The server holds the Conversation / Two pages
  Covers: The server holds the Conversation / No page open
  Covers: Records in the page / Note and reminder listed
  Covers: Records in the page / Failure put right
  Covers: Records in the page / From an item to its request
  Covers: Records in the page / Note of an earlier Conversation
