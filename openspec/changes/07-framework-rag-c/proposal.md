# Proposal

## Why

IRIS finds a Memory only when the query uses its words, and its web search is a fixed set of made up pages. Memories must be found by meaning, with the embeddings the documents already use, and the web must be searched for real when the person wants it. Source: `materiali/L14-materiali/spec-07_framework_rag.md` (R9, R10; AC11–AC13 and the memory part of AC10), last of three slices.

## What Changes

- A Memory is kept with its vector and the name of the model that made it; Recall compares by meaning, and by words where there is no usable vector.
- A failure of the embedding service never loses a Memory.
- `search_web` has a real version, chosen with `IRIS_WEB_SEARCH`, simulated by default (ADR-0016).
- A real search is charged to the budget of the Run, its fee included.
- The pages found by a real search are listed as links under the answer, and on standard error at the terminal.

## Capabilities

### New Capabilities

### Modified Capabilities
- `memory`: Recall by meaning, vectors beside the Memories
- `tools`: the real search
- `configuration`: which search
- `run-budget`: fees beside the tokens
- `web-app`: pages of the web among the sources of an answer
- `cli`: the same at the terminal

## Impact

- Code repo `app` only; no new dependency. No contract changes.
- With an OpenAI key set, the text of each Memory and of each query of Recall is sent to OpenAI, also when the model is Claude; without the key Recall is by words, as today.
- Out of scope: vectors for the Memories already kept, tuning the threshold, reading a whole web page, hostile content (`11-security`).
