---
status: accepted
---

# `LLMResponse` is built positionally, in the contract's field order, with no defaults

The course contract lists the Canonical response's fields as `content, tool_calls: list[ToolCall], usage: Usage, finish_reason`, and later steps build on it unchanged. A plain dataclass cannot give `tool_calls` a default (an empty list) while keeping that order, so step 00 first made `LLMResponse` keyword-only; we reverse that: `LLMResponse` has no defaults and accepts positional arguments in exactly the contract's order, and every provider passes `tool_calls` explicitly (an empty list in step 00). Code written against the contract, ours or the course's, can then build it either way.

## Considered Options

- **Keyword-only with a default for `tool_calls`** (the first build): shorter calls, but `LLMResponse("x", [], Usage(1, 2), "stop")` raises `TypeError`, so any positional construction in a later step breaks.
- **Reorder the fields so the defaulted one comes last**: positional construction works, but in an order that differs from the contract's.

## Consequences

- Constructing `LLMResponse` without `tool_calls` is an error. This is deliberate: do not "fix" it by adding a default.
