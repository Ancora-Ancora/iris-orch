---
status: accepted
---

# Runs are traced in the local file, and a cost without a price is unknown

Each finished Run of `iris.chat`, `iris.web` and `iris.agent_hello` is recorded whole in the SQLite file of ADR-0010: its Turns, calls and outcomes, its request, the model, tokens, duration and cost. The course asks for a tracing tool and accepts local files; an external service would receive everything the person writes. A command and the page `Esecuzioni` read the traces.

Prices are not in the code, because they change: `IRIS_PRICES` gives them, per million tokens. Without a price the cost is unknown, never zero, and a limit in money stops the Run before the first request.

## Considered Options

- **An observability service** (LangSmith, Langfuse): better screens, but an account, a dependency and personal data sent out.
- **One JSON file for each Run**: readable, but a second place for personal data, outside the Owner's filter.
- **A table of prices in the code**: works at once, and is silently wrong the day a price changes.

## Consequences

- The file grows with every Run, and nothing deletes a trace yet: deleting waits for `11-security`, as for memories.
- Runs made before this change have no trace.
