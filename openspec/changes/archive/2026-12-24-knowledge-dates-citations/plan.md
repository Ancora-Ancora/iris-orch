# Dates and citations of the documents Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a date written as `data:` counts, a date the program cannot take is an error, and quoted words cited with the name of the document only are checked.

**Architecture:** two rules, each in the one module that owns it: the header of a document in `iris/rag/ingest.py`, the check of an answer in `iris/rag/citations.py`. No signature changes, so the page, the terminal and the evaluation suite follow without edits.

**Tech Stack:** Python 3.13, standard library `re`, pytest.

**Spec:** `openspec/changes/knowledge-dates-citations/proposal.md`, `specs/knowledge/spec.md`, `design.md` (binding).

## Global Constraints

- Worktree of both tasks: `.worktrees/knowledge-dates-citations/app`, branch `change/knowledge-dates-citations`, base `52d9469`; Python: `.venv/bin/python`.
- Code, comments, docs and commits in English; sample documents and answers in the tests in Italian.
- Tests never hit the network. No new dependency. Never read `materiali/`.
- `Citation`, `Chunk`, `IngestReport`, `check(answer, found)`, `_header(text)` keep their signatures.
- Existing tests pass unchanged; new cases are added.
- A date is only `YYYY-MM-DD`; the error message contains `2025-03-10`, the right form.
- Time linear in the length of the text: `test_long_answers_are_checked_quickly` stays under 3 seconds.
- Do not push. The two tasks touch the README in different lines and run one after the other.

## Review Focus

- `data:` indented, in a list or in a header left open: the same error as `date:` (Task 1, step 1).
- Minutes whose header is all `**Data:** ...` / `**Luogo:** ...`: an error, not a lost date (Task 1, step 1).
- A document whose name has spaces or brackets, cited without the number: found (Task 2, step 1).
- `[hr/a.md]` when only `a.md` was found: not verified (Task 2, step 1).
- A bracket that is not a citation after quoted words, `«Cresta» [1]`, `«Cresta» [nota]`: no warning (Task 2, step 1).

---

### Task 1: [iris-aex.27.1] Read `data:` as `date:` and refuse dates that differ or are in another shape

**Files:**
- Modify: `iris/rag/ingest.py` (`_KEY` … `_INNER`, `_header`)
- Modify: `README.md` (the point that begins "A file may begin with a header")
- Test: `tests/test_ingest.py`

**Interfaces:**
- Consumes: `_date(value: str) -> date`, which raises `_BadFile`; `day(text)`.
- Produces: nothing Task 2 uses.

- [ ] **Step 1: Write the failing tests**, each through `run(index, docs, path)` as the tests beside them

| Test | Between the two rules | Expected |
|---|---|---|
| `test_the_italian_name_of_the_date` | `data: 2025-03-10`; `Data: 2025-03-10`; `title: X\ndata:2025-03-10`; `titolo: X\n"data": "2025-03-10"`; `date: 2025-03-10\ndata: 2025-03-10` | no error; the segment has `date(2025, 3, 10)` and its content is `Corpo` |
| `test_a_date_that_cannot_be_taken_is_an_error` | `data: 10/03/2025`; `data: 10 marzo 2025`; `title: X\ndata:`; `date: 2025-03-10\ndata: 2024-01-01`; `date: 2025-03-10\ndate: 2024-01-01`; `title: X\n  data: 2025-03-10`; `- data: 2025-03-10`; `title: X\ndate = 2025-03-10`; `data = 10/03/2025`; `**Data:** 2025-03-10`; `**date**: 2025-03-10`; `**Data:** 10/03/2025\n**Luogo:** Roma`; `titolo = X\ndata = 2025-03-10` | one error that contains `2025-03-10`; `len(index) == 0` |
| `test_what_is_not_the_date_of_the_document` | `title: X\ndata di pubblicazione: 2025-03-10`; `title: X\ncreated: 2025-03-10`; `title: X\nmeta:\n  data: 2020-01-01` | no error; date `None`, content `Corpo` |
| `test_text_between_two_rules_stays_text` | `Verbale della riunione.\n**Data:** 2025-03-10`; `**Luogo:** Roma`; `Totale = 5`; `data = da definire` | no error; date `None`; the text between the rules is in the content |

  and `test_a_document_indexed_without_its_date_gets_it`: put in `index`, with `index.replace(...)` or a first `run` with `_header` replaced by one that gives `(None, text)`, a document that has `data: 2025-03-10`; a normal `run` then gives its segments the date.

- [ ] **Step 2: Run them and see them fail**

Run: `.venv/bin/python -m pytest -q tests/test_ingest.py`
Expected: the new cases of the first two tests fail on the date or on the missing error; those that describe today's behaviour may pass; no earlier test fails.

- [ ] **Step 3: Implement in `_header`**
  - The name `data` becomes `date` when a line is read, in `_KEY`, `_CLOSE` and `_INNER` alike.
  - Every value of `date` is kept; each goes through `_date`; two different ones raise `_BadFile("it declares two different dates: leave one, written as 2025-03-10")`.
  - A line in another shape is `name = value`, `**name**: value` or `**name:** value` (one or two marks, `*` or `_`). It does not make the block prose while the block is judged, but alone it does not make it a header either. If the block has no prose and one of these lines names `date`/`data` with a value that begins with a digit, raise `_BadFile("its date is in a shape that cannot be read: write `date: 2025-03-10`")`.
  - In every other case the block is treated as today.
  - Update the docstring, and the message for an indented date only if it needs it.

- [ ] **Step 4: Run them and see them pass**

Run: `.venv/bin/python -m pytest -q tests/test_ingest.py tests/test_index_files.py`
Expected: all pass, earlier cases included.

- [ ] **Step 5: README.** In the same point say: `data:` is the same as `date:`; only `2025-03-10` counts and any other form, two different dates or `**Data:** ...` is an error of that file; other names (`created:`, `data di pubblicazione:`) are ignored.

- [ ] **Step 6: Commit** `iris-aex.27.1 knowledge-dates-citations: read data: as date: and refuse a date that cannot be taken`

---

### Task 2: [iris-aex.27.2] Check a citation that names only the document

**Files:**
- Modify: `iris/rag/citations.py` (`_QUOTED`, `check`, `_names`; module and `check` docstrings)
- Modify: `README.md` (the point that begins "An answer cites as")
- Test: `tests/test_search_docs.py`

**Interfaces:**
- Consumes: `Found = dict[str, set[Segment]]` by identifier `name#position`; `Segment.source_ref`, the document; `_checked(words, names, found) -> Checked`, which takes the first name that holds.
- Produces: `check` unchanged in signature; for the new form `Citation.chunk_id` is the identifier of the segment that holds the words.

- [ ] **Step 1: Write the failing tests**

`test_a_citation_that_names_only_the_document`, with the fixture `versions` (`a2025.md` holds «tre giorni»). Verified, with `chunk_id == "a2025.md#0"` and the date of the document:
`«tre giorni» [a2025.md]`, `(a2025.md)`, `【a2025.md】`, ``[`a2025.md`]``, `([a2025.md])`, `**[a2025.md]**`, `. [a2025.md]`, `[fonte: a2025.md]`, `[vedi a2025.md]`, `[cfr. a2025.md]`, `[source: a2025.md]`, `[a2023.md, a2025.md]`, `[a2023.md e a2025.md]`, `[a2023.md#0, a2025.md]`, `[a2025.md](a2025.md)`.

`test_a_made_up_citation_of_a_document_is_shown`: one `Checked` with no citation for `«quattro giorni» [a2025.md]`, `«tre giorni» [a2023.md]`, `«tre giorni» [altro.md]`, `«tre giorni» [hr/a2025.md]`, `«tre giorni» (note di casa.txt)`; and the same still shown after `«tre giorni» [a2025.md#0]. `.

`test_a_document_mentioned_is_not_a_citation`: `check` gives `[]` for `Vedi [a2025.md].`, `Il file (a2025.md) lo dice.`, `«tre giorni» [a2025.md](https://x.it/a2025.md)`, `«Cresta» [1]`, `«Cresta» [nota]`, `«Cresta» (il file a2025.md è vecchio)`, `«tre giorni» secondo a2025.md`.

`test_the_first_segment_that_holds_the_words_is_the_one_cited`: segments `a [b], c.md#2`, `#10`, `#1` where 10 and 2 hold the words: `«words» [a [b], c.md]` gives `chunk_id` ending in `#2`.

Add to the texts of `test_long_answers_are_checked_quickly`: `"«a» [b.md] " * 5_000`, `"«a» [" + "b " * 20_000 + ".md]"`, `"«a» [" + "b.md, " * 10_000`.

- [ ] **Step 2: Run them and see them fail**

Run: `.venv/bin/python -m pytest -q tests/test_search_docs.py`
Expected: the first, second and fourth fail because `check` gives `[]`; the third may pass already; no earlier test fails.

- [ ] **Step 3: Implement in `_names`** (`_QUOTED` must also let a round bracket with a document name through)
  - A bracket right after the words, of any of the three shapes, counts when its content, without backticks and without one opening `fonte:`, `source:`, `vedi` or `cfr.`, is a list (separators of `_listed`) of names of documents: the `source_ref` of a segment found, or a text that ends in `.md` or `.txt`, whatever the case. The name of a document found is tried whole first, since it may hold brackets and commas.
  - Each document becomes the identifiers of its segments found, in order of position as a number; one never found becomes its own name, which no segment has, so the citation does not hold.
  - `[...]` followed by `(` and an address with `://` is a link: no citation.
  - A list that mixes documents and identifiers gives the names of both.
  - Group the segments by document once for each `check`, not once for each citation.

- [ ] **Step 4: Run them and see them pass**

Run: `.venv/bin/python -m pytest -q tests/test_search_docs.py tests/test_evaluation.py tests/test_web_knowledge.py`
Expected: all pass, the time test included.

- [ ] **Step 5: README.** In the same point say: with the name of the document only, `«words» [name.md]`, the words are looked for in its passages found; `[name.md]` without words is a mention; `«words»` followed by a name without brackets or number is not checked.

- [ ] **Step 6: Commit** `iris-aex.27.2 knowledge-dates-citations: check a citation that names only the document`

---

After both: the full suite in parallel parts and `pip wheel`, then the final review of the branch against `main`.
