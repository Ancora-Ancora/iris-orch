# Design

## Context

See `proposal.md` for the why and `grill.md` for the decisions. Today:

- `chunk(text, policy)` (`iris/rag/ingest.py`) cuts one page at a time; `ChunkPolicy` is `size`, `overlap`, `strategy`, and is part of the digest of a file, so another policy already means indexing again.
- `check` (`iris/rag/citations.py`) finds the words of a Citation in a text whose spaces and line ends were made one space: the lines are lost, and `_holds` says only yes or no.
- `source_lines` and `_sources` of `iris/web/view.py` show what `check` gives. `CaseRunner` (`iris/runtime/cases.py`) shows how one request runs in a store thrown away.
- The suite reads `evals/*.json` and the page `reports/*.json`, not their subfolders.

Measured on 2026-12-27 without a model, on the course's transcriptions: of twelve cells, 11 are whole with `recursive` or `fixed` 800, 12 with the headings repeated; but with simulated embeddings only 6 or 7 are among the five Segments found, for every policy at 800. Search may weigh more than chunking: hence the numbers beside those of R11.

## Goals / Non-Goals

**Goals:** the course's signatures as declared (`CellRef`, `citation_supports`); one rule for what «contains» means; a comparison that tells apart what chunking, search and model lost.

**Non-Goals:** better search; a table that goes on over a page without its headings, whose rows stay without them (the report says how many cells this costs); a module for other slices: the comparison is a command used once in a while.

## Decisions

1. **One matcher.** `_holds` becomes a search that gives where the words are, on a plain text that keeps its line ends: `_plain` leaves one `\n` where a run of spaces has one, and a space of the words matches either. `check` holds exactly when it did. A small public `contains(words, text)`, which does not regard case, serves `support.py` and the comparison.
2. **`Checked` gains `extract` and `headings`**, both empty when the Citation does not hold. `extract` is the match with its lines, with the two heading lines before it when added; `headings` are the cells of those added, without empty ones, and serve only to show them. A word cut by a hyphen at the end of a line is in the extract as it was quoted. `Citation` does not change. *Rejected:* headings in `Citation.quoted` (no longer words quoted), quotations that skip text with `[...]` (a «not» skipped turns the meaning over), asking the model for the headings (it would measure its obedience).
3. **What a table is**: a line with a bar, then a line of only bars, dashes, colons and spaces with a dash in it, then the lines with a bar up to the first without. One function finds the tables of a text, used by `chunk` and by the extract, in `iris/rag/tables.py`. A quotation is contiguous, so only the table in which it **begins** can lack its headings: they are added when it begins after the heading line. If the words are in the Segment more than once, the first place counts, as today.
4. **`citation_supports`** (`iris/rag/support.py`): same `source_ref`; some line of `quoted` contains row and value; `quoted` contains the column. The comparison gives it `Citation(chunk_id, source_ref, extract)`.
5. **Strategy `table`** in `chunk`: a passage takes whole rows while they fit; when a table goes on, the next begins with its two heading lines, counted in `size`. Heading lines are never left without a row at the end of a passage: they move to the next with it. A row that does not fit with the headings goes alone, without them; one longer than `size` is cut as text. An overlap never begins inside a table. `STRATEGIES` gains the name; the defaults of `ChunkPolicy` stay the course's. *Rejected:* one Segment a row as `heading: value` (no longer the text of the document, and it fills the five places of a search).
6. **One constant** `CHUNKING` in `iris/rag/ingest.py`, used by the command and as the default of `ingest`. It is `ChunkPolicy()` until the live comparison, and is changed only by task 2.3.
7. **The command** `iris/rag/compare_chunking.py` compares one corpus at a time. For each policy: a `DocumentIndex` in a temporary folder, always closed; `ingest` with that policy; for each question a new file, store and `AgentLoop`, with the registry of IRIS without `read_document`, web search and `crea_documento`: a model that reads the whole page would go round the chunking. Settings, `k` and threshold are those of IRIS; the simulated one has a threshold for `WordEmbeddings`, as the suite.
8. **What counts as the value given**: the answer without its marker and without the quoted words that have a bar. Since the model is asked to quote whole rows, a wrong answer that quotes the right row would else count as right. «L'autonomia è di «115 km» [...]» still counts. The space between a number and its unit or currency sign does not count here (`150€`, `€ 150`, `42kg`), in the answer and in `accept`, for both corpora alike; Citations and cells keep the strict matcher. A line of a passage found that the answer copies outside quotation marks (a Markdown table, a block quoted with `>`, a fenced block) is a row quoted too, and what names a source (`[scheda.pdf#p2]`) says nothing: neither counts. A small table the model writes by itself counts.
9. **Cells whole and found** use the same check as Citations, on the text of the Segments. The cells found come from a search made by the program with the question as it is written, so that no model decides the number on which D8 breaks a tie.
10. **Simulated**: `--transcriptions FILE` has the shape of the course's `letture-visive.json`, `{"scheda.pdf": {"testo": "[pagina 1]\n\n..."}}`, and is refused with `--live`. Its pages are put in a temporary folder of Readings under the key each page would have, so that the ordinary ingestion finds them kept. The scripted model searches with the question, then quotes the row of the value from the first Segment that holds the cell's row and value; it says that it does not know when there is none.
11. **Live**: the kept Readings of the person are used and added to, so an interrupted comparison never pays a page twice. All documents are looked at before the first is sent, for the numbers told. The Runs go to `reports/chunking/<instant>-live.json`, a new file each time, with policies, questions, numbers, tokens and `complete`; a shape of its own, not that of the suite. A request that the service failed gave no answer: it is asked again at most twice, after a wait, and the file says how many times. A Run stopped by a limit of IRIS is an answer missing, not an error: it counts as not right, and the comparison stays complete. A search result over the size of IRIS is put in the Archive as always, and the comparison says how many Runs of each chunking had one, since longer passages meet it first. `--live` is the consent of who types it; the agent that builds asks the user first.
12. **The rule** of the choice is applied to the sums of the two corpora, by hand, in `docs/chunking.md`: best is the highest number of answers right and supported; candidates are those within one of it; then most cells found, fewest tokens, the policy in use. The rule is committed before the live run. A comparison not complete chooses nothing: both corpora must be complete, and only one that is not may be run again, with the user's agreement. The rule uses the numbers the command counts; a judgement found wrong by eye is told beside them and changes nothing. When the policy in use is not among those still equal at the end, the first of them in the order printed.
13. **Our corpus** in `evals/chunking/`: `documenti/` with three PDFs drawn by a script beside the one of the fixtures, `letture.json`, `domande.jsonl`. The ruled table goes on over a page twice, once with its headings again and once without.
14. **The texts of the Tools** grow by one sentence each: budgets of demos and tests set to the token are measured again, not guessed.
15. **`iris.demo_pagina`** gets a document with a table and a request on it, so that the new line can be seen without a key.

## Contract

N/A - no dependent repos touched

## UI

- `/` - roles: the person - states: a source from a row of a table without its headings, one with the headings quoted, one from a sentence, one not verified, a table with many long headings - viewports: desktop, mobile

  preview: sketch accepted (chosen by delegation on 2026-12-27; the user may correct it)

```
Fonti
  scheda.pdf, pagina 2, data non indicata, letta da un'immagine
  «| Tour | 95 km | 115 km |»
  Colonne: Modalità, VB-10, VB-10 X        <- new
```

At the terminal: `[source: scheda.pdf, page 2, no date, read from an image: «| Tour | 95 km | 115 km |», columns: Modalità, VB-10, VB-10 X]`.

## Risks / Trade-offs

- [The matcher of Citations is the most fragile part of IRIS] → decision 1 changes what it gives, not what it accepts; the tests of today stay as they are.
- [The column is looked for anywhere in the extract, as the course declares: a row quoted whole with all headings supports each of its values] → the answer must also give the expected value; said among the limits of the report.
- [One Run for each question is noise] → a difference of one question decides nothing; three repetitions would cost three times as much.
- [The model may not quote the whole row] → the same for every policy; Citations that do not support are a number of their own.
- [Another chunking changes what the evaluation cases and demos find] → their documents are short; the whole suite runs in task 2.3.
- [The live comparison is refused or fails half-way] → the choice stays `recursive` 800/100, and the report says why.

## Migration Plan

Nothing to do: an index of before goes on working, and the next `python -m iris.rag.ingest` makes it again if the chunking changed. To go back, the constant.
