# Tasks

## 1. app: dates and citations

- [x] 1.1 [app] Read `data:` as `date:` and refuse dates that differ or are in another shape, in `iris/rag/ingest.py`; say in the README which names and form count and that others are ignored; verify with new cases in `tests/test_ingest.py`, one of them a file indexed before without its date that gets it when indexed again
  Covers: How a date is declared / Italian name
  Covers: How a date is declared / Other form of the value
  Covers: How a date is declared / Both names
  Covers: How a date is declared / Other shape
  Covers: How a date is declared / Other name
  Covers: How a date is declared / Text between two rules
- [x] 1.2 [app] Check a citation that names only the document, in `iris/rag/citations.py`; say in the README what is checked and what is not; verify with new cases in `tests/test_search_docs.py`, the texts of `test_long_answers_are_checked_quickly` extended to the new form, and the existing cases unchanged
  Covers: Citations that can be checked / Citation that holds (AC3)
  Covers: Citations that can be checked / Citation made up
  Covers: Citations that can be checked / Nothing found (AC6)
  Covers: Citations that can be checked / Only the document is named
  Covers: Citations that can be checked / Only the document is named, and it does not hold
  Covers: Citations that can be checked / Document mentioned

## Workflow follow-up

- `/mra-verify` runs the course contracts of L14 on the result, as the last lesson built.
- Archive with `/mra-archive`, which updates `openspec/specs/knowledge/spec.md`.
