# Design

## Context

`build_registry` makes the Tools; `run_as_dict` holds every result; `Accounts` records Runs; the page draws lists that unfold. The framework of `07-framework-rag-a` is not touched. A trial of Chroma 1.5.9 (2026-12-23): works with the network cut off, cosine distance, filter on a number, 1.8 s to import, 374 MB with what it brings, usage statistics on by default. Decisions: ADR-0015, `GLOSSARY.md` (Document, Segment, Citation).

## Goals / Non-Goals

**Goals:** the course's contracts as declared; retrieval measurable without a key.

**Non-Goals:** better retrieval than the basic one.

## Decisions

1. **One folder, one index.** The person puts files in `documenti/` and runs one command. The index is in `data/knowledge/`, the same for every Owner and read only during a Conversation. Both are git-ignored.
2. **A segment is named by its document and position**, `hr-smart-working-2025.md#3`, so an answer can be read by a person and a new indexing does not change the names of what did not change.
3. **`ChunkPolicy(size=800, overlap=100, strategy="recursive")`**, in characters: paragraphs, then lines, sentences, words. `fixed` is the other strategy. Written by us: about thirty lines, no other package.
4. **The date is a number in the index** (`20250310`), because Chroma filters on numbers; `Chunk.date` is a date.
5. **A file is indexed whole or not at all**: its vectors are had before its earlier segments are removed. A file whose embeddings fail stays as it was and is an error; after two failures in a row the others are not tried. A path outside the folder is an error.
6. **`Embeddings` is an interface**; the real one is in `iris/providers/`, with `openai` and no other library. The simulated one gives vectors chosen by the test.
7. **Citations are written `«words» [document#3]`.** The Tool asks for this form; `check(answer, found)` checks them against the results of `search_docs` in the Trace. Spaces, the shape of quotation marks and the marks of bold, italics and code do not count, and part of a number is not a quotation; the common variants of the form are read too. The page puts the sources under the answer; the terminal prints them on standard error.
8. **`search_docs` is offered only when there is an index with segments**: without documents every request stays as it is today.
9. **Chroma is imported only when an index is opened**, and only by `iris/rag/index.py`.
10. **The sample corpus of the tests and of the demo is ours**: the Ventura Bike documents are course material and are not copied into the repo. The live trial reads them from `materiali/`.

11. **Reading never writes; a rebuild goes aside.** `current.json`, in the folder of the index, names the subfolder in use and changes at each write: whoever reads opens the index again when it does. An index of another model, or damaged, is built in a new subfolder that takes its place at the end (`commit`), so an open page neither disturbs it nor loses the old one. An index still good is not replaced by one in which some embeddings failed. One program at a time writes (a lock of the system), and only folders marked as ours are deleted.
12. **The evaluation cases** may expect `cites` (a citation of this document that holds) and `dated` (a text the answer may give only together with another, its date).

## UI

preview: sketch, accepted by delegation. It reuses the pattern of `Archivio`.

```
 Conoscenza
 Metti i documenti in documenti/ e avvia: python -m iris.rag.ingest
 I testi vengono inviati a OpenAI per essere indicizzati.

 Documenti
   hr-smart-working-2025.md      1 marzo 2025, 6 segmenti
   note-riunione.md              data non indicata, 2 segmenti

 (sotto una risposta)
   Fonti
   hr-smart-working-2025.md, 1 marzo 2025: «tre giorni a settimana»
   Citazione non verificata: «quattro giorni»
```

- Nothing yet: `Qui troverai i documenti che IRIS può consultare.`
- Index of another model: `I documenti vanno indicizzati di nuovo: il modello è cambiato.`

## Module design

### knowledge

`iris/schemas/knowledge.py` (`Chunk`, `ChunkPolicy`, `Citation`, `IngestReport`); `iris/rag/ingest.py` (`ingest`, `chunk`, the command); `iris/rag/index.py` (the only one that knows Chroma: `replace`, `remove`, `nearest`, `documents`); `iris/rag/retriever.py` (`Retriever.search(query, k=5, after=None)`, `EmbeddingMismatch`); `iris/rag/embeddings.py`; `iris/rag/citations.py`. Callers: `search_docs`, the page, the suite; later `08-multimodal`, which adds other origins behind the same `Chunk`.

## Risks / Trade-offs

- [A document tells the model what to do] → its text is data in a Tool result; critical calls still ask the person; hostile cases are for `11-security`.
- [A citation that holds does not prove the sentence before it] → the page shows the words quoted, so the person can judge.
- [The threshold stops what is unrelated, not what is related and has no answer] → the Tool asks the model to say so; measured on the corpus of the course in the live trial.
