# Proposal

## Why

IRIS knows what the person told it, not what is in their documents. It must find the passage that answers, say where it comes from in a way that can be checked, prefer the version in force, and say so when nothing is there. Source: `materiali/L14-materiali/spec-07_framework_rag.md` (R4–R8, R11–R13; AC3–AC10, AC14–AC16, AC19; the memory part of AC10 is in `07-framework-rag-c`), second of three slices.

## What Changes

- Markdown and text documents of one folder are segmented and indexed with one command (ADR-0015).
- A read-only Tool `search_docs`, with an optional date limit; origin and date come before the text.
- Citations in the answer are checked by the program against the segments found.
- `IRIS_EMBEDDING_MODEL` and `IRIS_RETRIEVAL_MIN_SCORE`.
- Menu entry `Conoscenza`: what is indexed, read only; the sources under an answer.

## Capabilities

### New Capabilities
- `knowledge`: ingestion, segments, search, dates, citations

### Modified Capabilities
- `configuration`: embedding model, threshold, folder
- `cli`: command to index, demo without a key
- `web-app`: the view `Conoscenza` and the sources of an answer
- `evaluation`: a case on two versions of a document

## Impact

- Code repo `app` only; new dependency `chromadb`, exact version. No contract changes.
- Out of scope: PDF and images (`08-multimodal`), uploading from the page, hybrid search and reranking, recognising versions of a document, memory by meaning and web search (`07-framework-rag-c`).
