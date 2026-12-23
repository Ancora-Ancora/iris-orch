# Design

## Context

`MemoryStore.recall` compares words. `Embeddings`, its simulated form and `embeddings_from_config` exist since `07-framework-rag-b`. `search_web` is made by `build_registry`; the registry is built before the Run, the budget changes at each Run and is reached through `Meter`. Decisions: ADR-0010, ADR-0015, ADR-0016.

## Goals / Non-Goals

**Goals:** signatures of `remember`, `recall` and `MemoryEntry` unchanged; everything provable without a key.

**Non-Goals:** one index for Memories and documents; better ranking than the course asks.

## Decisions

1. **Vectors in a table of their own**, `memory_vectors(memory_id, user_id, model, vector)`, in the same file: an existing file needs no migration and the Memories stay readable as text. The vector is kept with length 1, as 32-bit numbers, so the similarity is one product.
2. **The vector is asked before the transaction**: a slow service never keeps the file busy. For the memory the wait is at most 10 seconds and there is no second attempt.
3. **Only `EmbeddingError` falls back to words**; any other error is a defect and shows.
4. **Without a vector of the model in use nothing is asked**: a query costs nothing when there is nothing to compare.
5. **A Memory without a vector stays without**: the course asks for words in that case, and a hidden second attempt would send texts at a moment nobody expects.
6. **`open_kept` gives the embeddings to the memory** when there is an OpenAI key; everything that uses the memory passes there. Demos and tests give their own, or none.
7. **Two parts for the search**: `iris/real/web_search.py` declares the Tool, shapes and charges; `iris/providers/openai_web_search.py` is the only one that knows the service.
8. **A result is the text the service puts beside an address, on the same line**, without the marks of the citation: before it when the address closes the text, after it when the address opens the line. One address found twice is one result with both texts. The search is required, not left to the model of the service.
9. **The Tool charges `meter.budget`**, that of the Run in progress, with `RunBudget.spend(usage, model, fee)`, since the signature of `charge` is the course's; it asks first whether the model of the search may spend, so a missing price stops it before any request. The loop reads the budget before each request, so a search that uses it up stops the next request, not itself.
10. **The outcome says `"simulated": false`**: from this the page and the terminal know that the addresses are real.

## UI

preview: sketch, accepted by delegation. It reuses `Fonti` of `07-framework-rag-b`.

```
 (sotto una risposta)
   Fonti
   hr-smart-working-2025.md, 1 marzo 2025: «tre giorni a settimana»
   Orari della biblioteca civica  (link)
   comune.example.it
```

## Module design

### web search

Interface: `make(search, meter) -> (ToolSpec, function)` for the Tool; `WebSearch.model` and `WebSearch.search(query) -> Found(passages, usage, fee, problem)` for the transport; with a `problem` the search was paid but gave nothing to rely on. Seam: the transport, injected in the tests. Rejected: an injected OpenAI client as the only seam, since every test would then speak the vendor's format; one `Search` interface shared with the simulated version, which has no spending and no failures. Callers: `build_registry`, given the pair by the commands.

## Risks / Trade-offs

- [Two scales in one order: similarity and share of words] → asked by the course; both go from 0 to 1, and a Memory found by words says at least one of them.
- [The text of a Memory leaves the computer] → README says so; without a key nothing leaves.
- [The passages are written by a model] → the address is always there, and the Tool says that they are summaries.
- [Whether the default model accepts the hosted search is not proven without a live run] → recorded as not tried until the person agrees to one.
