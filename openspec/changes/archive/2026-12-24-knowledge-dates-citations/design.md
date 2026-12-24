# Design

## Context

`_header` in `iris/rag/ingest.py` reads the lines between the first two rules: a line `name: value` is a field, any other makes the block prose, and prose stays text unless it holds `date`. `check` in `iris/rag/citations.py` ties quoted words to an identifier `name#number`, in brackets or not. Every caller passes there: the page, the terminal, the evaluation suite. Documents and their index: ADR-0015.

## Goals / Non-Goals

**Goals:** a date or a citation that the program can judge is never dropped in silence; one place for each rule; time linear in the length of the text.

**Non-Goals:** guessing a date; reading a citation out of common language.

## Decisions

1. **`data` becomes `date` when a line is read**, so every rule of `date` holds for it at once: no space after the colon, indented or in a list, header left open, header with prose. Rejected: a second field checked at the end, which would need each rule twice.
2. **Only `YYYY-MM-DD`.** `10/03/2025` is March or October according to the reader. Rejected: reading Italian dates, for which the course's contract has no place either.
3. **Two dates that differ are an error under one name too** (`date:` twice): today the first wins in silence. The values are compared as dates.
4. **A date in another shape is looked for only in a block that is a header**: every line is `name: value`, a line that goes on from it, or a pair in the other shapes (`name = value`, `**name**: value`, `**name:** value`, `**name: value**`, any of them or `name: value` after a list mark `*` or `+`). There, `date` or `data` in another shape with a digit in its value (`lunedì 10 marzo 2025` too) is an error. A block with a sentence is text, as now: the date stays readable in it. Rejected: looking in the whole block, which would refuse documents that begin with prose between two rules.
5. **The document alone counts only in brackets right after the words**, with the separators already accepted before an identifier. In the brackets there may be only names of documents, separated as identifiers are, after an optional `fonte:`, `source:`, `vedi` or `cfr.`. A name is one of a document found, which may hold spaces, or any other that ends in `.md` or `.txt`. Rejected: names without brackets, since a file is often named in a sentence with quoted words that are not from it.
6. **The first segment by position that holds the words is the one cited**: the result is the same at every run. `Citation.chunk_id` is that segment, so the contract is unchanged.
7. **The whole name must match**: `[a.md]` is not `hr/a.md`, as already for identifiers.
8. **A bracket followed by an address in parentheses is a link**, not a citation. `[a.md](a.md)` is still one.
9. **Brackets that mix `a.md` and `b.md#3`** try each one: it is enough that one holds, as now for a list of identifiers.

## Contract

N/A - no dependent repos touched

## Risks / Trade-offs

- [A document indexed until now is refused, e.g. minutes that begin with `**Data:** 10/03/2025` and `**Luogo:** Roma` between two rules, or an English header with `data: sales.csv`] → the error shows the right form; the README says it; the other files are indexed all the same.
- [A document refused leaves the index, as any that cannot be read] → it returns at the next indexing after the correction.
- [Words true in the document but in a passage the Conversation did not find are shown as not verified] → right by the requirement: the model has not read them.
- [A quoted name followed by a file that is not a document, `«Orari» [appunti.md]`, gives a warning] → accepted: a warning too many, not one too few.
- [Words without brackets, `«words» secondo a.md`, still give no warning] → accepted in the grill, and said in the README.

## Migration Plan

Nothing to migrate. The dates written as `data:` are read at the next `python -m iris.rag.ingest`: what a file declares is part of its digest, so a file with the same bytes is indexed again.
