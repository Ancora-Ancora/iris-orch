# Tasks

## 1. app: the memory

- [x] 1.1 [app] Keep vectors beside the Memories and recall by meaning, with the fallback by words; wire `open_kept`; verify with `tests/test_memory_meaning.py`
  Covers: Recall by meaning / No word in common (AC11)
  Covers: Recall by meaning / Below the threshold (AC11)
  Covers: Recall by meaning / Vector of another model (AC12)
  Covers: Recall by meaning / Same model as the documents (AC10)
  Covers: Embeddings that fail / Failure while keeping (AC12)
  Covers: Embeddings that fail / Failure while looking
  Covers: Embeddings that fail / No key
  Covers: Recall of Memories / At most as many as asked (AC3)
  Covers: Recall of Memories / Recent before old (AC4)
  Covers: Recall of Memories / More relevant before recent
  Covers: Recall of Memories / Nothing relevant

## 2. app: the web

- [x] 2.1 [app] Write `iris/real/web_search.py`, `iris/providers/openai_web_search.py`, the setting and the fees of the budget; offer it in every command; verify with `tests/test_web_search.py`
  Covers: Real search / Same declaration (AC13)
  Covers: Real search / Pages with their address
  Covers: Real search / Addresses before, after and inside the text
  Covers: Real search / Nothing found (AC13)
  Covers: Real search / Service down
  Covers: Which web search / Default
  Covers: Which web search / Not valid
  Covers: Which web search / No key for the real one
  Covers: Fees of a search / Tokens and fee
  Covers: Fees of a search / Answer that cannot be read
  Covers: Fees of a search / Budget used up
  Covers: Simulated search / Pages found
  Covers: Simulated search / Nothing found
  Covers: Fees of a search / Limit reached by a search
- [x] 2.2 [app] List the pages found under the answer, in the page and at the terminal; verify with tests of the view and of the commands, and a script in the browser at 1440 and 390 px
  Depends on: 2.1
  Covers: Pages of the web under an answer / Real search
  Covers: Pages of the web under an answer / Simulated search
  Covers: Pages of the web under an answer / Address that is not of the web
  Covers: Pages of the web under an answer / Where the Memories go
  Covers: Text is never code / Markup in an answer
  Covers: Text is never code / Direction characters in a message
  Covers: Pages of the web at the terminal / Real search at the terminal

## 3. app: documents and live runs

- [x] 3.1 [app] Update `README.md`, `CLAUDE.md` and `.env.example`; write the live tests of the memory by meaning and of the search, not run without the person's yes; verify that they are deselected by default
  Depends on: 1.1, 2.1
  Covers: Live run of the search / Recent fact
