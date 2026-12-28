# free-table-reading

- Topic: the textual Reading of a PDF rebuilds its ruled tables, free and with nothing sent, and a setting lets the automatic choice prefer it to the visual one
- Status: closed 2026-12-28

Our own slice, with no course spec. All choices were delegated by the user on 2026-12-28 ("take the best decisions") and reported to them. Bound by the user decision of 2026-12-28 in the roadmap: ruled tables are always rebuilt, the automatic choice stays the course's (AC3 of `materiali/L15-materiali/spec-08_multimodal.md`), a setting prefers the free Reading.

## Decisions

### The setting
- D1 (2026-12-28): `IRIS_RULED_TABLES`, `visual` (default) or `text`: how the automatic choice reads a PDF with ruled tables. Read like the other settings; any other value is a `ConfigError`. Why: it names the one case it decides, and the default leaves AC3 and its contract test as they are. Binds: app.
- D2 (2026-12-28): it holds wherever the choice is automatic: indexing and `read_document`. A Reading asked by name (`text`, `visual`) is never changed by it. Why: a document must not be read one way when indexed and another when opened. Binds: app.
- D3 (2026-12-28): `extract(ref, mode)` and `choose` take it as an optional keyword whose default is the course's choice; the callers pass it from the settings. `iris.rag.compare_chunking` does not pass it, so its comparisons stay comparable with `docs/chunking.md`. Why: the signature is a fixed contract, and a contract test must not depend on the environment. Binds: app.

### The choice
- D4 (2026-12-28): with `text`, a page with ruled tables no longer asks for the visual Reading when all of them can be rebuilt (D7) and the rest of the page, tables taken out, would be read textually by the rules of today: not in columns, images within a fifth of the page. Words beside a table, or two tables side by side, make the page unfit. Why: the free Reading is chosen only where it loses nothing that the program can see. Binds: app.
- D5 (2026-12-28): one choice for the whole document, as today: one unfit page and the document is visual. Why: `mode_used` is one, in a course contract; a choice for each page is another change. Binds: app.
- D6 (2026-12-28): the rule given with the result says it: `page 2 has a table with borders, rebuilt from its text`, or that page 2 has a table that its text cannot rebuild. Why: R3 asks for a reasoned choice. Binds: app.

### Rebuilding a table
- D7 (2026-12-28): a ruled table (at least 2 rows and 2 columns, as today) is rebuilt whole or left exactly as the textual Reading gives it today. It is left when: cells are merged or missing; two cells of one row have several lines; a word crosses a border or is turned; a cell holds an image, a drawing or a mark of a symbol font; tables overlap or are one in the other. Why: a wrong pairing of row and value is worse than no table, because nobody sees it. Binds: app.
- D8 (2026-12-28): Markdown, one line a row; the lines of a cell are joined by a space, a hyphen at the end of a line stays, `|` is written `\|`, an empty cell stays empty. Why: it is the shape that `iris/rag/tables.py`, the chunking `table` and the extract of a Citation already know. Binds: app.
- D9 (2026-12-28): tables and text come in the order of the page, from the top; no word is lost and none is given twice. A page without a rebuilt table gives the very text of today. Binds: app.
- D10 (2026-12-28): tables are rebuilt in every textual Reading, also with the setting at `visual`. Why: user decision; who asks for `text` gets the best that is free. Binds: app.

### Headings, and tables that go on over a page
- D11 (2026-12-28): the first row is the headings, unless the table goes on from the page before: it is the first thing of its page and that one the last of its own, but for one line of header or footer, with the same number of columns at the same places (3 points). Then:
  - first row equal to those headings, or set apart from its own rows by its font: it is the headings;
  - else, when the headings of the page before are set apart by their font: they are repeated here;
  - else nothing tells a row from headings: the headings are left empty and every row is a row.
  Why: taken blindly, `Direzione | 4` becomes a heading, the chunking repeats it over every row and a Citation could prove a false thing. Binds: app.
- D12 (2026-12-28): for D11 the pages before may be looked at, back to where the table begins, also when only one page is asked; of them only the headings are given. Why: the same page must have the same text when indexed and when opened. The scenario *Pages kept apart* of the `reading` spec is to be made precise. Binds: app.

### What is already there
- D13 (2026-12-28): the setting enters the digest of an indexed PDF only when it is `text`, with a version of the rebuilding. So nobody who leaves the default indexes anything again; who changes it has the PDFs looked at again by the next `python -m iris.rag.ingest`, without `--anew`: it pays embeddings again, and pages only when going to `visual` with pages never transcribed (told, and within `--max-pages`, as today). Until then the index goes on working. Images are not touched. Binds: app.
- D14 (2026-12-28): with `text`, the free Reading wins also over pages already transcribed and paid. They stay in `data/readings/` and are used again if the setting goes back. Why: the choice depends on the file and on the setting, never on what happens to be kept; and the words come from the file, not from a model. Binds: app.
- D15 (2026-12-28): a source read textually is not marked "letta da un'immagine", as today for text. No change in the page. Binds: app.

### Tool, demo, proof
- D16 (2026-12-28): the description of `read_document` says that `text` also rebuilds tables with drawn borders and that `visual` is for scans, photos, tables without borders or with merged cells; `auto` stays the advice. Why: today it sends the model to the paid one for every table, going round the setting. Budgets of tests and demos set to the token may move. Binds: app.
- D17 (2026-12-28): `iris.demo_multimodale` shows the table rebuilt under `text`, and the choice for each file with both values of the setting. Binds: app.
- D18 (2026-12-28): proven by tests with no key: documents drawn by `tests/draw_fixtures.py` for each case of D7 and D11, and the cells of the questions of `evals/chunking/`. The numbers on the course's six PDFs go in `docs/reading.md`, of them only names of questions and counts. No live run: nothing is sent. `docs/chunking.md` is not changed. Binds: app.
- D19 (2026-12-28): no new library; `iris/harness/pdf.py` stays the only module that knows `pdfplumber`, and gives pages with their tables already Markdown. Its rebuilding goes in a module of its own if `pdf.py` grows past reading it easily. Binds: app. ADR: `docs/adr/0017-pages-are-read-on-this-computer-or-shown-to-the-model-as-images.md` (made precise)

## Verified facts
- F1: with the rules D8 and D11, all 12 cells asked on the course's six PDFs are whole in one Segment (value, row and column) cut with `table` 1200/100. The six documents, 18 pages, have no merged cell and nothing in columns outside their tables: all are expected to be read for free (words beside a table, D4, and the drawings inside cells, D7, were not measured). Source: throwaway measure of 2026-12-28 on the code of `08-multimodal-c`, no model.
- F2: on our corpus, reading textually, 10 cells of 12 are whole: all but n06 and n07, on the page of the price list that goes on without headings and whose headings have no font of their own. The visual Reading has the same ten (`docs/chunking.md` of the app). Source: same measure.
- F3: `org-organigramma-2025.pdf`, page 3, goes on with a table without its headings, which are bold on page 2: D11 repeats them. Without D11 its first row would be the headings. Its columns move by 2 points between the pages, hence the tolerance of 3. Source: same measure.
- F4: a table with only its outer borders, the line under the headings and that between the columns gives one row `Nord Sud | 3 2`: rows are lost with nothing said. Of the 218 rows of ruled tables in the two corpora and the course's example, none has two cells of several lines, so the condition of D7 stops it without leaving out a real table there. Source: same measure.
- F5: `pdfplumber` gives a cell covered by a merged one as `None`, an empty one as `""`; tables with horizontal lines only are not found, and stay to the rule of the columns. Source: same measure.
- F6: about 0.1 seconds a page to look at the tables. Source: same measure.
- F7: a document read textually today by the automatic choice has no ruled table, so its text does not change with this slice (D9, D13). Source: `iris/harness/multimodal.py`, `_rule_of_pages`.
- F8: `iris-app` PR #21 (`08-multimodal-c`), whose code this slice needs (`iris/rag/tables.py`, the chunking `table`), was merged into `main` on 2026-12-28. Source: `gh pr view 21`; merge `64b58c8`.

## Rejected alternatives
- R1: a boolean, or a setting for the Reading as a whole (`IRIS_READING=text|visual|auto`), for D1. Why not: the first does not say what it prefers, the second would send scans and columns to a Reading that loses them.
- R2: a fourth value of `ExtractMode`, for D1. Why not: the course's contract test wants exactly three.
- R3: the setting read inside `extract`, for D3. Why not: the course's contract test would then depend on the `.env` of who runs it.
- R4: the choice made page by page, for D5. Why not: it would save more, but it changes what `mode_used`, the cost and the marks of the sources mean.
- R5: repeating the value of a merged cell in each cell it covers, for D7. Why not: right for headings over several columns, wrong for a total; the program cannot tell.
- R6: headings always repeated from the page before, for D11. Why not: when nothing sets them apart, a new table with the same columns would get the headings of another, and nobody would see it.
- R7: headings always empty on the page where a table goes on, for D11. Why not: safe, but it loses columns that the file tells clearly (F3).
- R8: pages already transcribed preferred to the free Reading, for D14. Why not: the same file would be read in two ways on two computers.
- R9: a live comparison of the two Readings, for D18. Why not: it costs money to measure what F1 and F2 already tell without a model.

## UI
No screen changes, so no preview.

## Open points
- None. O1, the merge of PR #21, is settled (F8).

## Out of scope
- Tables without borders or with horizontal lines only, columns, merged cells: they stay visual.
- The choice page by page (R4).
- The setting in the page: the Settings entry arrives with `09-deep-agent-skills`.
