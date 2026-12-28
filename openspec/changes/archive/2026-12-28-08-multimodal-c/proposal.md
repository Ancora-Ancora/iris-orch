# Proposal

## Why

IRIS cuts every document in the same way, and nobody has measured what that does to tables: a value can lose the heading of its row or column, and a Citation of the right document can then prove nothing. This change measures it on PDFs with tables, columns and images, counts only the Supporting citations, and chooses the chunking of IRIS from those numbers. Source: `materiali/L15-materiali/spec-08_multimodal.md` (R11, R12; AC12, AC13), last of three slices. It builds on the index of ADR-0015 and the Readings of ADR-0017; its live reports follow ADR-0013.

## What Changes

- A program check says whether a Citation supports a value of a table: value, heading of its row and heading of its column.
- A Citation that holds also gives its extract: the words quoted, with the headings of their table when these were not quoted. The person sees those headings beside the words, in the page and at the terminal.
- The Tools that find and read documents tell the model to quote the whole row of a table.
- A third way to cut, `table`: a table is cut only between rows, and each passage that goes on with it repeats its headings.
- A command that compares chunkings on a folder of PDFs and a file of questions: simulated and free by default, live on request.
- A corpus of our own for it, with at least ten questions; the course's six PDFs are read by path and never copied.
- One live comparison, a report with its numbers, and the choice they give, by a rule fixed beforehand. If it is another chunking than today's, the next indexing indexes every document again by itself.
- `iris.demo_multimodale citazioni`, without a key.

## Capabilities

### New Capabilities

None.

### Modified Capabilities
- `knowledge`: Supporting citations, the extract, whole rows quoted, tables cut between rows, one chunking chosen by measure
- `evaluation`: the comparison of chunkings, its numbers, its corpus, its rule and its report
- `cli`: the comparison command, the demo of the Citations, the headings at the terminal
- `web-app`: the headings under a source

## Impact

- Code repo `app` only; no new dependency. `AgentRun`, `Citation`, the memory and the Approval gate do not change.
- An index made before goes on working; the first indexing after a change of chunking asks for embeddings again, but for no page, since the Readings are kept.
- The live comparison costs at most 23 pages and 96 Runs, some 600,000 tokens, and needs the person's consent.
- Out of scope: a free Reading that rebuilds ruled tables (roadmap impact on `iris-aex.26`); better search; a judge for claims in free text; giving headings to a table that goes on over a page without them.
