# Tasks

## 1. app: the index

- [ ] 1.1 [app] Write `iris/schemas/knowledge.py`, segmentation and header, `iris/rag/embeddings.py`, `index.py`, `ingest.py`, the settings; verify with `tests/test_ingest.py`
  Covers: Ingestion of documents / Missing path (AC7)
  Covers: Ingestion of documents / No paths
  Covers: Ingestion of documents / Indexed again
  Covers: Dates of documents / Declared, missing, wrong (AC14)
  Covers: Settings of the knowledge / Threshold not valid (AC10)
  Covers: Index command / Document taken away
- [ ] 1.2 [app] Write `iris/rag/retriever.py` and the measures of retrieval; verify with `tests/test_retriever.py`
  Depends on: 1.1
  Covers: Relevant segments / At most k (AC4)
  Covers: Relevant segments / Below the threshold (AC9)
  Covers: Relevant segments / Right document without the answer (AC19)
  Covers: One embedding model for an index / Another model (AC8)
  Covers: Dates of documents / Limit on the date (AC15)

## 2. app: answers with sources

- [ ] 2.1 [app] Write `search_docs` and `iris/rag/citations.py`, offer the Tool in every command; verify with `tests/test_search_docs.py`
  Depends on: 1.2
  Covers: Search as a Tool / Through the registry (AC5)
  Covers: Search as a Tool / Service of the embeddings down
  Covers: Citations that can be checked / Citation that holds (AC3)
  Covers: Citations that can be checked / Citation made up
  Covers: Citations that can be checked / Nothing found (AC6)
  Covers: Versions in conflict / Instruction with the results
- [ ] 2.2 [app] Write the case on two versions and `iris/demo_conoscenza.py`; update `README.md` and `CLAUDE.md`; verify with the suite and tests of the demo
  Depends on: 2.1
  Covers: Case on two versions of a document / Version in force (AC16)
  Covers: Knowledge demo without a key / Without network

## 3. app: the page

- [ ] 3.1 [app] Draw the view `Conoscenza` and the sources under an answer; verify with tests of the view and scripts in the browser at 1440 and 390 px
  Depends on: 2.1
  Covers: Documents in the page / Nothing indexed
  Covers: Documents in the page / Index of another model
  Covers: Sources of an answer / One holds and one does not
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Views of the page / Unknown address
