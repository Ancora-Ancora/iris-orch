# 08-multimodal-c Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task, with superpowers:test-driven-development in every task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** choose how IRIS cuts its documents by measuring it on PDFs with tables, counting only the Citations that support the value.

**Architecture:** one matcher in `iris/rag/citations.py` that also says where the words are; one table finder, `iris/rag/tables.py`, used by the extract and by the new strategy `table`; one check, `iris/rag/support.py`; a command, `iris/rag/compare_chunking.py`, that runs the real ingestion, `search_docs` and `AgentLoop` on a temporary index for each policy. The choice is one constant, `CHUNKING`.

**Tech Stack:** Python 3.13, pytest, Chroma (only through `iris/rag/index.py`), the page of `iris/web` without a build, Playwright scripts for the browser.

**Spec:** `openspec/changes/08-multimodal-c/proposal.md`, `specs/` (`knowledge`, `evaluation`, `cli`, `web-app`) and `design.md`, in the orchestrator `/home/pc/source/repos/iris/iris-orch`. They bind; this plan only orders the work.

## Global Constraints

- Worktree of every task: `/home/pc/source/repos/iris/iris-orch/.worktrees/08-multimodal-c/app`, branch `change/08-multimodal-c`. Never write in `iris-app/`. Commit message: `<bd-id> 08-multimodal-c: <summary>`, one commit a task, more only for review fixes.
- Python: `.venv/bin/python` of the worktree (3.13), already installed. No new dependency.
- English everywhere, except what the person reads in the page (`iris/web/texts.py`, `iris/web/static/index.html`, `iris/demo_pagina.py`) and the contents of documents and requests of demos, tests and corpus.
- No test uses the network or a key. No live run outside Task 7, and there only after the user says yes.
- What makes a Citation hold does not change: the existing cases of `tests/test_search_docs.py` and `tests/test_read_document.py` are not edited in Task 1.
- `Citation`, `AgentRun` and the defaults of `ChunkPolicy` (`800`, `100`, `recursive`) do not change. `CHUNKING` is changed only by Task 7.
- Fixed by the course: `CellRef(source_ref, row, column, value)`, `citation_supports(citation: Citation, cell: CellRef) -> bool`, in `iris/rag/support.py`.
- Only `iris/rag/citations.py` says that a Citation holds; only `iris/rag/index.py` imports Chroma. Every index a test or the command opens is closed.
- The course's files are read by path from `materiali/L15-materiali/capacita-multimodali/` and never copied, in whole or in part, into the repo: not their questions, values, texts or company names. The solution folders of the course (`materiali/*/NN_*/`) are not opened.
- Tests: run only those named in the task, once red and once green. The full suite runs in `/mra-verify`, also for Task 7, whose text in `tasks.md` asks for it.

## Review Focus

1. A quotation that crosses line ends, or follows a hyphen at the end of a line (`"[ \0]"` in `_however_cut`): it must hold as today now that the text keeps its `\n`. Pinned in Task 1.
2. Lines that vanish when compared (blank, only `***`) or join (a word cut by a hyphen) above a table: the headings must still be those of the right table. Pinned in Task 1.
3. A heading line longer than the size, or a table that ends the text with no `\n`: `chunk` ends, loses no text and passes no size. Pinned in Task 2.
4. A search result over `IRIS_MAX_TOOL_RESULT_TOKENS` (five passages of 1200 characters come close to 2000): the model sees only a portion; Citations are still checked on the whole result. Pinned in Task 6.
5. A question whose answer holds no Citation, or a Run that stops for its limits: the comparison goes on, counts it as not right and does not stop with a stack trace. Pinned in Task 6.

---

### Task 1: [iris-aex.26.1] Supporting citations and extract

**Files:**
- Create: `iris/rag/tables.py`, `iris/rag/support.py`, `tests/test_support.py`
- Modify: `iris/rag/citations.py` (`Checked`, `_checked`, `_holds`, `_however_cut`, `_plain`), `CLAUDE.md` (contracts, own names)

**Interfaces — Produces:**
- `iris/rag/tables.py`: `@dataclass(frozen=True) class Table: start: int; rows: int; end: int` (offsets in the text: the heading line, the first row after the two heading lines, the end of the last row with its line end); `tables(text: str) -> list[Table]`; `cells(line: str) -> tuple[str, ...]`, stripped, empty ones left out. A table is as design decision 3 says; one with no row under its two heading lines counts too.
- `iris/rag/citations.py`: `contains(words: str, text: str) -> bool`, the matcher without regard to case; `Checked` gains `extract: str = ""` and `headings: tuple[str, ...] = ()`, both last.
- `iris/rag/support.py`: `CellRef`, `citation_supports`, and `missing(citation: Citation, cell: CellRef) -> str | None`, the reason a Citation does not support, `None` when it does. `citation_supports` is `missing(...) is None`: one rule.
- Reasons, in this order: `it is of another document`, `the heading of the row is not on the line of the value`, `the heading of the column is missing`. A value that is not there at all: `the value is missing`, second in the order.

- [ ] **Step 1: Failing tests in `tests/test_support.py`.** `HEAD = "| Modalità | VB-10 | VB-10 X |\n|---|---|---|"`, rows `| Eco | 150 km | 180 km |`, `| Tour | 95 km | 115 km |`, `| Turbo | 60 km | 75 km |`; `CELL = CellRef("scheda.pdf", "Tour", "VB-10 X", "115 km")`. One test for each scenario of *Citation that supports a value* and of *Extract of a citation*, with the texts of the spec, among them:

```python
def test_value_of_another_row_does_not_support():
    quoted = f"{HEAD}\n| Tour | 95 km | 110 km |\n| Turbo | 60 km | 115 km |"
    assert not citation_supports(Citation("scheda.pdf#0", "scheda.pdf", quoted), CELL)

def test_row_quoted_without_headings_gets_them():
    one = checked("«| Turbo | 60 km | 75 km |» [scheda.pdf#0]", TABLE)   # helper: check() on one Segment
    assert one.quoted == "| Turbo | 60 km | 75 km |"
    assert one.extract == f"{HEAD}\n| Turbo | 60 km | 75 km |"
    assert one.headings == ("Modalità", "VB-10", "VB-10 X")

def test_only_the_value_quoted_holds_and_does_not_support():
    one = checked("«115 km» [scheda.pdf#0]", TABLE)
    assert one.citation is not None and one.extract == f"{HEAD}\n115 km"
    assert missing(replace(one.citation, quoted=one.extract), CELL) == "the heading of the row is not on the line of the value"
```

  Then the cases of *Review Focus* 1 and 2: words across two lines of prose, and across `socio-\neconomico`, hold and give an extract with the line end of the Segment (the cut word as it was quoted); a table under a blank line, a line `***` and a word cut by a hyphen gets its own headings; with two tables in a Segment, the second row gets those of the second; a quotation that begins in the heading line gets none; one that begins on the line of dashes gets only the heading line; empty heading cells are not in `headings`; a citation not verified has both fields empty. For `tables`: escaped or missing outer bars, a table at the end of the text without `\n`, a line with a bar and no line of dashes is no table.
- [ ] **Step 2:** `.venv/bin/python -m pytest -q tests/test_support.py` → fails at the import.
- [ ] **Step 3: Implement.** `_holds` becomes a function that returns the match and its line, on lines made plain one by one from the original ones (each remembering its number), then joined with `\n`: line numbers stay right when lines vanish or join. A space of the words matches a space or a `\n`, also after a hyphen. The tables are found on the original text of the Segment; `headings` are cells of the original line, without emphasis.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q tests/test_support.py tests/test_search_docs.py tests/test_read_document.py tests/test_verification.py tests/test_web_knowledge.py` → all pass, the last four unedited.
- [ ] **Step 5:** in `CLAUDE.md` add `CellRef`, `citation_supports` to the course contracts and `contains`, `missing`, `Table`, `tables`, `Checked.extract`, `Checked.headings` to our own names. Commit: `iris-aex.26.1 08-multimodal-c: citations that support a value, and their extract`.

### Task 2: [iris-aex.26.2] Strategy `table`, constant `CHUNKING`

**Files:**
- Modify: `iris/schemas/knowledge.py` (`STRATEGIES`), `iris/rag/ingest.py` (`chunk`, `_run`, default of `ingest`)
- Test: `tests/test_ingest.py`, `tests/test_ingest_media.py`

**Interfaces — Consumes:** `tables`, `Table` of Task 1. **Produces:** `ChunkPolicy(size, overlap, "table")`; `CHUNKING: ChunkPolicy` in `iris/rag/ingest.py`, `ChunkPolicy()`. The default of `ingest` is read when it is called (`policy: ChunkPolicy | None = None`), so that a test may change the constant.

- [ ] **Step 1: Failing tests in `tests/test_ingest.py`,** one a scenario of *Tables cut between rows*:

```python
def test_a_long_table_is_cut_between_rows():
    rows = [f"| riga {n:02} | {n * 10} km | {n * 12} km |" for n in range(40)]
    found = [c.content for c in chunk("\n".join([HEAD, *rows]), ChunkPolicy(400, 100, "table"))]
    assert len(found) > 3 and all(len(c) <= 400 and c.count(HEAD) == 1 for c in found)
    assert [line for c in found for line in c.split("\n") if line.startswith("| riga")] == rows

def test_without_tables_it_cuts_as_recursive():
    assert chunk(PROSE, ChunkPolicy(300, 50, "table")) == chunk(PROSE, ChunkPolicy(300, 50, "recursive"))
```

  And: a row longer than the size is cut, no passage is over the size, every other row is whole; a row that fits alone but not with the headings is alone without them; text before a table shares a passage with it only if at least one row fits, else the headings go to the next; after a table the overlap does not begin inside it; a heading line longer than the size, and a table that ends the text without `\n`, lose no word (*Review Focus* 3); a Markdown file with a long table, indexed with `table`, gives Segments with rows and headings.
- [ ] **Step 2: Failing tests for the constant.** `tests/test_ingest.py`: after an index made with `ChunkPolicy(300, 50, "fixed")`, a search finds and cites its Segments. `tests/test_ingest_media.py`: a folder with a scan is indexed by the command, `CHUNKING` is changed with `monkeypatch`, the command runs again with no argument: every document is cut again and the fake provider has received no other page.
- [ ] **Step 3:** run the new tests → they fail (`strategy must be one of recursive, fixed`; no `CHUNKING`).
- [ ] **Step 4: Implement** as design decision 5: the end of a passage is found as in `recursive`; when it falls inside a table it moves back to the end of the last whole row, or to the start of the table when no row fits. A passage that goes on with a table is its two heading lines and the next rows, all counted in `size`.
- [ ] **Step 5:** `.venv/bin/python -m pytest -q tests/test_ingest.py tests/test_ingest_media.py tests/test_schemas.py` → pass. Commit: `iris-aex.26.2 08-multimodal-c: tables cut between rows, one constant for the chunking`.

### Task 3: [iris-aex.26.3] Whole rows, headings at the terminal, demo `citazioni`

**Files:**
- Modify: `iris/tools/search_docs.py`, `iris/tools/read_document.py` (`SPEC.description`), `iris/rag/citations.py` (`source_lines`), `iris/demo_multimodale.py`, `README.md`, `CLAUDE.md`
- Test: `tests/test_search_docs.py`, `tests/test_read_document.py`, `tests/test_demo_multimodale.py`

**Interfaces — Consumes:** `Checked.headings`, `Checked.extract`, `missing` of Task 1.

- [ ] **Step 1: Failing tests.** Both descriptions hold, word for word: `For a value of a table copy its whole row as it is written, bars included.` `source_lines` gives `[source: scheda.pdf, page 2, no date, read from an image: «| Tour | 95 km | 115 km |», columns: Modalità, VB-10, VB-10 X]` for a row, and for a sentence the line of before. `iris.demo_multimodale citazioni` exits 0 and prints four Citations of the cell `115 km`, each checked with `check` on Segments written in the demo: row quoted whole (`supports`), the row of another mode, `115 km` alone, and the same row in another document; the last three with the reason given by `missing`.
- [ ] **Step 2:** run them → they fail.
- [ ] **Step 3: Implement;** the demo prints through `check` and `missing`, never a verdict written by hand. Document `citazioni` in `README.md` and `CLAUDE.md`, and in the text at the top of the demo.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q tests/test_search_docs.py tests/test_read_document.py tests/test_demo_multimodale.py tests/test_demo_pagina.py tests/test_demo_contesto.py tests/test_documents.py tests/test_context_images.py tests/test_live_conversation.py`. A budget set to the token that now fails is measured again and the new number written with how it was measured; no assertion is loosened.
- [ ] **Step 5:** commit `iris-aex.26.3 08-multimodal-c: whole rows quoted, headings beside a source at the terminal`.

### Task 4: [iris-aex.26.4] `Colonne:` under a source in the page

**Files:**
- Modify: `iris/web/view.py` (`_sources`), `iris/web/texts.py`, `iris/web/static/index.html` (template `source`), `app.js` (`drawSource`), `style.css`, `iris/demo_pagina.py`
- Test: `tests/test_web_view.py`, `tests/test_web_static.py`, `tests/test_web_knowledge.py`, `tests/test_demo_pagina.py`; browser script `.worktrees/08-multimodal-c/qa-ui/c1-columns.mjs` (not versioned)

**Interfaces — Consumes:** `Checked.headings`. **Produces:** `texts.columns(headings: tuple[str, ...]) -> str | None`, `Colonne: Modalità, VB-10, VB-10 X`; each source of the view gains `"columns": str | None`, passed through `visible_only`; `TABLE_REQUEST` in `iris/demo_pagina.py`.

- [ ] **Step 1: Failing tests** for the three cases of `columns` (a row; headings quoted or a sentence, `None`; not verified, `None`), for the template and its class, and for the demo: `TABLE_REQUEST = "Quanta autonomia ha la VB-10 X in modalità Tour?"` finds `scheda.md`, a new document of `_DOCUMENTS` with a sentence and the table, and answers with three Citations: the row without headings, a sentence, words that are not there.
- [ ] **Step 2:** run them → they fail.
- [ ] **Step 3: Implement.** The line is an element of its own under `q`, hidden when `columns` is null, colour `--soft`, wrapping as the rest of the source does.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q tests/test_web_view.py tests/test_web_static.py tests/test_web_knowledge.py tests/test_demo_pagina.py` → pass.
- [ ] **Step 5: Browser.** Copy `lib.mjs` from `.worktrees/08-multimodal-b/qa-ui/`, change `APP` and `SHOTS`, link its `node_modules`. The script checks at 1440 and 390 px, light and dark: the line under the row, none under the other two; twelve long headings (a demo of its own beside the script) wrap with `noSideScroll`; `clean`. Look at the screenshots. Commit: `iris-aex.26.4 08-multimodal-c: the headings of a table under a source`.

### Task 5: [iris-aex.26.5] Corpus `evals/chunking/`

**Files:**
- Create: `tests/draw_chunking.py` (draws with `Page` and `pdf` of `tests/draw_fixtures.py`), `evals/chunking/documenti/*.pdf` (three), `evals/chunking/letture.json`, `evals/chunking/domande.jsonl`, `tests/test_chunking_corpus.py`

**Interfaces — Produces:** `letture.json`: `{"<file>.pdf": {"testo": "[pagina 1]\n\n...\n\n[pagina 2]\n\n..."}}`; `domande.jsonl`: one object a line with `id`, `question`, `answer`, `cell` (`source_ref`, `row`, `column`, `value`), `accept` (list of lists of texts).

- [ ] **Step 1: Failing test** `tests/test_chunking_corpus.py`: three PDFs, each `choose(media_ref(path)).mode is ExtractMode.VISUAL`; pages of each PDF equal to the `[pagina N]` of its transcription, in order; every cell in the transcription of its document (row and value on one line, column in it); at least ten questions with unique ids, no question among the `input` of `evals/*.json` nor among those in `tests/live/`; `read_cases(CASES)` still gives the seven cases.
- [ ] **Step 2:** run it → it fails.
- [ ] **Step 3: Draw.** (a) A ruled table long enough to go on over a page twice: the second page repeats the headings, the third does not; at least 45 rows in all, several with the same value in other rows. (b) Two columns of text and a table without borders. (c) An image with its caption and a small ruled table. Invented firm and data, nothing of the course's. Transcriptions follow `INSTRUCTION` of `iris/harness/multimodal.py` (Markdown tables, one line between brackets for a figure). Twelve questions: seven on (a), of which at least two on the page without headings, three on (b), two on (c). The script writes the same bytes at every run.
- [ ] **Step 4:** run the test → passes. Render each page to a PNG in the scratchpad and look at it: nothing cut, nothing over something else, same words as the transcription. Commit: `iris-aex.26.5 08-multimodal-c: a corpus of our own for the comparison of chunkings`.

### Task 6: [iris-aex.26.6] The command `iris.rag.compare_chunking`

**Files:**
- Create: `iris/rag/compare_chunking.py`, `tests/test_compare_chunking.py`
- Modify: `iris/harness/multimodal.py` (one public function), `README.md`, `CLAUDE.md`, `evals/chunking/domande.jsonl` (add `["€ N,00"]` to the `accept` of the six questions on a price: n01, n03, n04, n05, n06, n10)

**Interfaces — Consumes:** Tasks 1 to 3 and 5; `CaseRunner._converse` and `_indexed` (`iris/runtime/cases.py`) as the model of a Run in a store thrown away. **Produces:**
- `iris/harness/multimodal.py`: `reading_keys(ref: MediaRef, model: str) -> dict[int, str]`, the key in `Readings` of each page.
- `iris/rag/compare_chunking.py`: `POLICIES` (`fixed` 800/100, `recursive` 800/100, `table` 800/100, `table` 1200/100); `Question(id, question, cell: CellRef, accept: tuple[tuple[str, ...], ...])`; `read_questions(path) -> list[Question]`; `right(answer: str, accept) -> bool` (design decision 8); `Numbers` with `right`, `supporting`, `not_supporting`, `segments`, `right_and_supported`, `unverified`, `whole`, `found`, `tokens`; `main(argv=None) -> int`; errors as `CompareError`, printed `iris: ...` with exit 1.

- [ ] **Step 1: Failing tests of the parts,** without a Run: `read_questions` on our file, on a file in the course's shape written in the test, and `line 3` in the error when `cell` is missing; `right` for the alternatives of the spec, for `115 km` said in the sentence, and for `95 km` said beside the whole row that holds `115 km` (not right); the space between a number and its unit or currency sign does not count, in the answer and in `accept`: `150€` and `42kg` are right for `150 €` and `42 kg`, `€150` for `€ 150`, `76cm` for `76 cm`, while `1.150€` is not right for `150 €`, nor `150 kWh` for `150 kW`; `--policy table:300`, `--policy other:300:0` and a single `--policy` are errors that name the option before the folder is read.
- [ ] **Step 2: Failing tests of the simulated comparison** on `evals/chunking`, two policies at least: exit 0; four numbers and the others for each policy, one line a question, the words `simulated` and `decides nothing`; `table` finds more whole cells than `fixed` at a small size (`fixed:300:0`, `table:300:0`), and more answers right and supported; the person's `IRIS_DB`, `IRIS_INDEX`, `IRIS_READINGS` are untouched (folders of the test, compared before and after); `read_document` is not among the Tools offered; a page missing from the transcriptions is an error with document and page; a document that fails is an error that names it, before any question; a cell whole in no Segment found counts in `whole` and not in `found`; a search result long enough to be archived still gives checked Citations (*Review Focus* 4).
- [ ] **Step 3: Failing tests of the live path,** with fake provider and `WordEmbeddings` injected with `monkeypatch`: pages and Runs told before the first request (5 pages, 10 questions, 4 policies: `5 pages`, `40 Runs`), with the documents and questions whose text goes to the embeddings; without credentials exit 1, no stack trace, nothing sent; kept Readings are not sent again; a Run that fails, or stops for its limits (*Review Focus* 5), has its line, counts as not right, the others go on, exit 1 and `complete` false; Ctrl-C after two Runs leaves a file with those two and `complete` false; the file is `reports/chunking/<instant>-live.json`, a new one each time, and `iris/runtime/reports.py` does not list it; `--transcriptions` with `--live` is refused.
- [ ] **Step 4:** run them → they fail.
- [ ] **Step 5: Implement.** Order: options, questions, documents looked at (pages missing), what leaves the computer, then for each policy a temporary index, always closed, `ingest` with every argument given (so that it never reads the configuration by itself), then the Runs. The registry is IRIS's `build_registry` without `web`, `reader` and `writer`, and without `search_web`. The file of a live comparison is written again whole after each Run (`write_whole`). `whole` and `found` use `citation_supports` on `Citation(chunk.id, chunk.source_ref, chunk.content)`; `found` comes from `Retriever.search(question)`. The Citations of an answer are given to `citation_supports` with their extract. The simulated model searches with the question, then quotes the row from the first Segment that has row and value on a line; the pages transcribed are put in a temporary `Readings` with `reading_keys`. For it alone the size above which a result is archived is raised, except in the test of *Review Focus* 4. `tokens` are those of the Runs; those of the page readings are told apart.
- [ ] **Step 6:** `.venv/bin/python -m pytest -q tests/test_compare_chunking.py tests/test_multimodal.py tests/test_evaluation.py tests/test_web_reports.py` → pass; the first file alone in about a minute at most.
- [ ] **Step 7:** run it simulated on our corpus and, by path, on the course's (`documenti/pdf`, `documenti/domande-tabelle.jsonl`, `letture-visive.json`), all four policies; put both tables in the report of the task, not in the repo. Document the command in `README.md` and `CLAUDE.md`. Commit: `iris-aex.26.6 08-multimodal-c: a command that compares chunkings on tables`.

### Task 7: [iris-aex.26.7] Rule, live comparison, choice

**Files:**
- Create: `docs/chunking.md`
- Modify: `docs/live-runs.md`; `iris/rag/ingest.py` (`CHUNKING`) and `tests/test_ingest.py` only if the rule chooses another policy

- [ ] **Step 1:** write `docs/chunking.md` with question, corpora, policies, what each number means, the limits of `design.md` (*Risks*) and the rule of design decision 12, with an example of its own (18 and 17 right and supported, 15 and 19 cells found: the second). No numbers yet. Commit: `iris-aex.26.7 08-multimodal-c: the rule that chooses the chunking, before the numbers`.
- [ ] **Step 2 (controller, not a subagent):** ask the user for the live comparison, with the pages and Runs the command would tell (at most 23 pages, 96 Runs, some 600,000 tokens), what leaves the computer, and which credentials and folder of Readings are used. Wait for the answer. No answer or no: Step 4 with `CHUNKING` as it is, and the report says that it was not measured live.
- [ ] **Step 3 (after a yes):** run it once on each corpus. A failure is recorded and not repeated without asking again; a comparison not complete chooses nothing. Record both in `docs/live-runs.md`.
- [ ] **Step 4:** complete `docs/chunking.md`: date, model, numbers of both corpora, their sum, the rule applied step by step, choice, limits, cells lost by the search and by the page without headings. Set `CHUNKING` to the choice; when it changes, `tests/test_ingest.py` pins it.
- [ ] **Step 5:** check that the diff of the branch holds nothing of the course's documents but identifiers and numbers (search it for every value, row and column of their questions). Run `.venv/bin/python -m iris.runtime.verification` (simulated evaluation suite) and `.venv/bin/python -m pytest -q tests/test_ingest.py tests/test_ingest_media.py tests/test_search_docs.py tests/test_compare_chunking.py`. Commit: `iris-aex.26.7 08-multimodal-c: the chunking chosen by measure`.
