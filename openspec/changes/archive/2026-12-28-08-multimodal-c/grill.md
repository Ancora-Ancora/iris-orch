# 08-multimodal-c

- Topic: which chunking IRIS uses for its documents, chosen by measuring it on PDFs with tables, counting only the Citations that support the value (`materiali/L15-materiali/spec-08_multimodal.md`, R11, R12; AC12, AC13)
- Status: closed 2026-12-27

All choices were delegated by the user on 2026-12-27 ("take the best decisions on your own") and reported to them.

## Decisions

### What supports a value
- D1 (2026-12-27): `iris/rag/support.py` holds `CellRef(source_ref, row, column, value)` and `citation_supports(citation, cell) -> bool` as the course declares them: same document; the value on the same line as the row heading; the column heading anywhere in `quoted`. Compared as Citations are today: whole words and whole numbers (`150` is not in `1.150`), without regard to case, spaces and marks of emphasis. Why: fixed contract, and one rule for what "contains" means. Binds: app.
- D2 (2026-12-27): `check` also gives the **extract** of a Citation that holds: the words quoted, on the lines they have in the Segment, preceded by the headings of the table when they are in a row of one and the headings are not among them. It is a new field of `Checked`; `Citation.quoted` and what makes a Citation hold do not change. The comparison gives `citation_supports` a `Citation` whose `quoted` is the extract. Why: a quotation is contiguous, so in a long table the headings could be quoted only with every row in between; and today `quoted` loses its line ends (F4), so "on the same line" could not be judged. Binds: app.
- D3 (2026-12-27): the extract is never widened to the rest of the row. Who quotes only `115 km` has a Citation that does not support. Headings come only from the same Segment: if the chunking lost them, they are missing. Why: AC13, and it is the very loss R11 measures. Binds: app.
- D4 (2026-12-27): the person sees the headings beside the words quoted, in the page and at the terminal. Why: what is counted as support must be what the person can see. Binds: app.
- D5 (2026-12-27): `search_docs` and `read_document` tell the model to copy, for a value of a table, the whole row as it is written, bars included. Why: without it the row heading is often left out of the quotation. Budgets of demos and tests set to the token will grow. Binds: app.

### The chunkings
- D6 (2026-12-27): a third strategy, `table`, beside `recursive` and `fixed`: as `recursive`, but a Markdown table is cut only between rows, and each passage that goes on with it repeats its two heading lines; no overlap inside a table; a row longer than `size` is cut as text. Written once in `chunk`, for every document, Markdown ones included. Why: the course's scenario asks for a chunking that keeps a row with its headings, and neither of the two there does (F1). Binds: app.
- D7 (2026-12-27): compared: `fixed` 800/100, `recursive` 800/100 (today's), `table` 800/100, `table` 1200/100; others with an option of the command. Why: the first two are those already available (R11), the third changes one thing only, the fourth tries the size, which F1 suggests matters. Four, because each costs a Run for every question. Binds: app.
- D8 (2026-12-27): the rule that chooses is fixed before the live run. The most questions answered with the right value and a Citation that supports it, over both corpora together. A difference of one question is noise: then the most questions whose whole cell is in a Segment found (no model decides it), then the fewest tokens, then today's. The result stands whatever it is, `recursive` included; the strategy `table` stays available. Why: a rule chosen after the numbers proves nothing. Binds: app.
- D9 (2026-12-27): the choice becomes one constant used by the ingestion command and by `ingest`; the defaults of `ChunkPolicy` stay those of the course. The policy is part of the digest of a file, so the next ingestion indexes every document again by itself: it pays embeddings, no page, since Readings are kept. An index of before goes on working. Binds: app.

### The measure
- D10 (2026-12-27): `python -m iris.rag.compare_chunking FOLDER --questions FILE [--policy strategy:size:overlap ...] [--live]`. One temporary index for each policy, never the person's; real `search_docs`, `k` and threshold as in IRIS; a new Conversation and store for each question. Before sending it says how many pages, Runs and texts leave the computer. Binds: app.
- D11 (2026-12-27): without `--live` it needs no key: `WordEmbeddings`, saved transcriptions and a scripted model that quotes the row of the value when a Segment found has it. It is said to be simulated, and never decides the choice. Why: tests, AC12 checked at any time, and the free part seen before paying. Binds: app.
- D12 (2026-12-27): for each policy the report gives the four numbers of R11 (answers with the value expected, Citations that support it, Citations of the right document that do not, Segments indexed) and beside them: questions right **and** supported, Citations not verified or of another document, whole cells among all Segments, whole cells among those found, tokens. Then one line for each question. Why: the extra ones tell whether chunking, search or model failed. A right value with a Citation that does not support is never counted as supported (AC13). Binds: app.
- D13 (2026-12-27): two corpora, reported apart. (a) **Ours**, versioned in `evals/chunking/`: three PDFs drawn by a script (a ruled table that goes on over a page, with and without its headings again; two columns with a table without borders; an image with its caption), their transcriptions written by us, at least ten questions. (b) **The course's** six PDFs and twelve questions, read by path from `materiali/`, never copied. Why: (a) makes the test repeatable and covers columns and captions, which (b) lacks; (b) is AC12's corpus and we did not draw it. Binds: app.
- D14 (2026-12-27): questions are JSON lines in the shape of the course's file: `id`, `question`, `cell`, `accept` (alternatives, each a list of texts that must all be in the answer). Why: the course's file is read as it is. Binds: app.
- D15 (2026-12-27): the report is `docs/chunking.md` in the app: date, model, both corpora, rule, choice and its limits; of the course's documents only the identifiers of the questions and the numbers. A live comparison also writes a new file with its Runs whole in `reports/chunking/` (git-ignored, as ADR-0013), apart from those of the suite, which cannot read it. Binds: app.
- D16 (2026-12-27): one live comparison with the user's consent, asked with its size: about 25 pages and 88 Runs, some 600,000 tokens. Recorded in `docs/live-runs.md`; never repeated to get a better result. If refused, the choice stays `recursive` and the report says that it was not measured live. Binds: app.
- D17 (2026-12-27): `iris.demo_multimodale citazioni`: four Citations, three of the right document, one that supports, each with the reason. Exercise 1, step 3, is in scope; exercise 2 was covered by `08-multimodal-a`. Binds: app.

## Verified facts
- F1: on the course's own transcriptions, cut by page with our `chunk`, the twelve cells still whole (row, value and column heading in one Segment) are: `recursive` 800 11, `fixed` 800 11, `recursive` 300 10, `fixed` 300 7, `fixed` 1200 10, `recursive` 1200 12; with the headings repeated 12 at every size tried (300, 500, 800, 1200). Source: throwaway measure of 2026-12-27, no model.
- F2: with simulated embeddings only 6 or 7 of the twelve whole cells are among the five Segments found, for every policy at 800: search may weigh more than chunking. Real embeddings are not measured yet. Source: same measure.
- F3: `pdfplumber` alone, for free, gives all twelve cells with their row and column from the six PDFs, which are read visually today because of their ruled tables. Source: `extract_tables` on the course's PDFs, 2026-12-27.
- F4: the words of a Citation lose their line ends. Source: `iris-app/iris/rag/citations.py`, `_checked`.
- F5: the page lists `reports/*.json` only, not its subfolders; the suite reads `evals/*.json` only. Source: `iris-app/iris/runtime/reports.py:105`, `iris-app/iris/runtime/cases.py:94`.
- F6: the course's question file and its transcriptions are in the notebook's folder, not in the reference solution, which was not opened. Source: `materiali/L15-materiali/capacita-multimodali/documenti/domande-tabelle.jsonl`.
- F7: tests that leave indexes open break the terminal tests (`iris-67l`, `iris-u2e`): the comparison closes each index it makes.

## Rejected alternatives
- R1: comparing only `recursive` and `fixed`, for D6. Why not: it meets R11, but not the scenario that asks for a chunking that keeps the headings.
- R2: one Segment for each row, written as `heading: value`, for D6. Why not: it is no longer the text of the document, and many tiny Segments fill the five places of a search.
- R3: quotations that may skip text with `[...]`, for D2. Why not: whoever skips a "not" turns the meaning over, and the rules on Citations are already the most fragile part.
- R4: asking the model to quote the headings too, for D2. Why not: it would have to copy every row in between, and the number would measure its obedience, not the chunking.
- R5: headings put into `Citation.quoted`, for D2. Why not: it would no longer be words quoted from the Segment, as the contract of the documents wants.
- R6: a measure of the search alone, without answers, for D12. Why not: R11 asks for answers and Citations; it stays as a column.
- R7: several repetitions of each question, for D16. Why not: three times the cost to refine a difference that D8 already treats as noise.
- R8: the comparison in the evaluation suite or in the page, for D10. Why not: it is a choice made once in a while, not a check at every change.

## UI
- `/` (sources under an answer): `preview: sketch accepted` (chosen by delegation on 2026-12-27; the user may correct it). One more line, only when the words quoted are in a row of a table and its headings are not among them. At the terminal the same, after the words.

```
Fonti
  scheda.pdf, pagina 2, data non indicata, letta da un'immagine
  «| Tour | 95 km | 115 km |»
  Colonne: Modalità, VB-10, VB-10 X        <- new
```

## Open points
- None that blocks the proposal. The consent for the live comparison (D16) is asked when it is ready to run.

## Out of scope
- A free Reading that rebuilds ruled tables (F3), in place of the visual one: it changes the automatic choice and is an effort of its own. Recorded as roadmap impact on `iris-aex.26`.
- Better search (words and meaning together, reranking), even if F2 is confirmed: the report says so, and the roadmap decides.
- A judge for claims in free text: non-goal of the course.
- A table that goes on over a page without its headings: Segments do not cross pages, so its rows stay without them. The report shows how many cells this costs.

## Placement
- D1 -> specs/knowledge *Citation that supports a value*; design, decisions 1 and 4
- D2 -> specs/knowledge *Extract of a citation*; design, decisions 1 to 4 (with a second field, `headings`, only to show them)
- D3 -> specs/knowledge *Extract of a citation* (Only the value quoted; Headings lost by the chunking)
- D4 -> specs/web-app *Headings of a table under a source*; specs/cli *Headings beside a source at the terminal*; design, *UI*
- D5 -> specs/knowledge *Whole rows quoted*; design, decision 14; tasks 1.3
- D6 -> specs/knowledge *Tables cut between rows*; design, decisions 3 and 5
- D7 -> specs/cli *Comparison command*
- D8 -> specs/evaluation *Rule that chooses the chunking*; design, decisions 9 and 12
- D9 -> specs/knowledge *One chunking chosen by measure*; design, decision 6
- D10 -> specs/evaluation *Comparison of chunkings*; specs/cli *Comparison command*, *Live comparison*; design, decisions 7 and 11
- D11 -> specs/cli *Comparison without a key*; design, decision 10
- D12 -> specs/evaluation *Numbers of a comparison*, *Where a value was lost*; design, decision 8 (made precise: a whole row quoted is not the value given)
- D13 -> specs/evaluation *Corpus of the comparison*; design, decision 13; tasks 2.1
- D14 -> specs/evaluation *Questions on cells*
- D15 -> specs/evaluation *Report of the comparison*; design, decision 11
- D16 -> specs/evaluation *Rule that chooses the chunking*, *Report of the comparison*; tasks 2.3
- D17 -> specs/cli *Citations demo without a key*; tasks 1.3
- F1, F2 -> design, *Context*; F4, F5 -> design, *Context*; F6 -> design, decision 10; F7 -> design, decision 7
- F3 -> proposal, *Impact* (out of scope, roadmap impact on `iris-aex.26`)
- R2, R3, R4, R5 -> design, decisions 2 and 5; R7 -> design, *Risks*
- UI `/` -> design, *UI*
