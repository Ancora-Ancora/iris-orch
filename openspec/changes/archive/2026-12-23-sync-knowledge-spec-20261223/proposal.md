# Proposal

## Why

`/mra-drift knowledge` (2026-12-23) found one requirement that no longer describes the code. *Ingestion of documents* says that a failed file leaves no segments. Since commit `e5b039f` a document whose embeddings cannot be had stays as it was, on purpose: design decision 5 of `07-framework-rag-b` says so, but its delta spec did not. The embeddings come from an outside service (ADR-0015): when it is down, the documents already indexed must not be lost.

Source of the requirement: `materiali/L14-materiali/spec-07_framework_rag.md`, R4 and AC7.

## What Changes

- *Ingestion of documents* tells two failures apart:
  - a file that cannot be read as a document leaves no segments, as today;
  - a file whose embeddings cannot be had keeps the segments it had, and is still an error that does not count.
- One scenario for each.
- No code changes: the behaviour is already in `main` and tested.

Out of scope, each a decision of its own that needs code: a date written as `data:`, and a citation that names a document without a segment (`«words» [a.md]`).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `knowledge`: *Ingestion of documents*, what a failed file leaves in the index.

## Impact

- Code repos: none changes. `app` already behaves so (`iris/rag/ingest.py`).
- Specs: `openspec/specs/knowledge/spec.md`, one requirement.
