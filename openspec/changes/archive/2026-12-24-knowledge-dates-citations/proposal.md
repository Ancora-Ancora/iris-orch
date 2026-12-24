# Proposal

## Why

Two mistakes in the person's documents, or in an answer about them, pass in silence today. A date written as `data: 2025-03-10`, the natural form for a person who writes in Italian, is ignored: the document is indexed without a date, so it is left out of a search by period and does not count when versions are in conflict. And made-up words cited with the name of the document only (`«words» [a.md]`) give no warning, though the program could check them.

Both were found by `/mra-drift knowledge` (2026-12-23) and settled in the grill of the same day. The **Citation** entry of the glossary says it already: when only the document is named, the program looks for the segment. The documents are those of ADR-0015; the change comes before `08-multimodal-a`, which extends the same citations.

Source spec: `materiali/L14-materiali/spec-07_framework_rag.md`, R6 and R11. The course fixes the field `date` in the form `YYYY-MM-DD`; `data` is an addition of ours.

## What Changes

- `data:` in the header of a document counts as `date:`.
- **BREAKING** for documents already in the folder: a file is refused with an error, where today it is indexed without its date, when
  - its `data:` is not in the form `YYYY-MM-DD`;
  - its header declares two different dates;
  - its header writes the date in another shape (`date = 2025-03-10`, `**Data:** 10/03/2025`).
- Other names (`created:`, `data di pubblicazione:`) stay ignored, and the README says so.
- `«words» [a.md]` is a citation: the words are looked for in the segments of that document found in the Conversation. It holds if they are there; else it is shown as not verified, also when the document was never found.
- `[a.md]` with no quoted words before it stays a mention, with no warning.

Out of scope: dates in other forms or under other names; `«words»` followed by the name of a document without brackets; words in single quotation marks. The model is still asked for the form with the number.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `knowledge`: how a document declares its date (added); *Citations that can be checked*, for a citation that names only the document.

## Impact

- `app` only: `iris/rag/ingest.py`, `iris/rag/citations.py`, their tests, the README.
- Fixed contracts (`Citation`, `Chunk`, `IngestReport`) unchanged; no new dependency; no screen changes.
- The evaluation suite reads citations through the same check: its `cites` expectation accepts the new form too.
