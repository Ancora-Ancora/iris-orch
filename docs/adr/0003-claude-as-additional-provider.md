---
status: accepted
---

# Claude is an additional Provider; OpenAI stays the default and the course reference

The course fixes OpenAI (Responses API) as IRIS's reference provider and allows only the `openai` library. We have no OpenAI key and want IRIS to run on Claude, so we add an Anthropic Provider behind the same Gateway, selected by configuration (`IRIS_PROVIDER`), while OpenAI stays the default and the provider every course spec, test and acceptance criterion is written against.

## Considered Options

- **Claude as the default provider**: IRIS runs on Claude out of the box, but every later lesson's defaults, model names and examples would need translating.
- **Claude replacing OpenAI**: drops the provider the course builds on; every later spec would diverge from ours.

## Consequences

- The Anthropic Provider is our own slice, outside the course specs; it adds a dependency the course does not allow, by explicit decision.
- Course contracts (`LLMProvider`, the Canonical response) are not changed for it: the Provider translates to them.
- Live runs may use either provider; each recorded run names the provider and model it used.

## Amendment (2026-12-23)

Claude is not carried into the framework steps. From `07-framework-rag` on, the loop runs on LangChain and then deepagents, where every provider needs its own adapter and its own tests; the user now takes an OpenAI key, and the course's embeddings (`text-embedding-3-small`) need one anyway, since Anthropic offers no embedding model. The Anthropic Provider keeps working for what it does up to `06-verification`; what IRIS says when it is selected afterwards is settled in the grill of `07-framework-rag`.

Settled in that grill (2026-12-23): the framework reaches the model through our `LLMProvider` (ADR-0014), so Claude keeps working in the loop; only the embeddings need OpenAI.
