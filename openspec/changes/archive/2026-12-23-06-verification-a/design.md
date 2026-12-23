# Design

## Context

`AgentLoop` checks a `TurnController` before each request; `ContextManager` asks for summaries through a `complete` it is given, and their tokens are outside the Run's usage. `Database` holds the file. Decisions: ADR-0012, `GLOSSARY.md` (Run budget, Trace).

## Goals / Non-Goals

**Goals:** the course's `RunBudget` and `Telemetry` with their signatures; the money of a Run counted whole, summaries included; one Run readable Turn by Turn without an account.

**Non-Goals:** changing `AgentRun`, `StopReason` or `AgentLoop.run`; a table of prices kept up to date.

## Decisions

1. **The budget is asked before a request and charged after it.** `RunBudget.stop(model)` tells why no request may be sent; `charge(usage, model)` records one. The overrun is at most one request.
2. **A missing price with a limit in money uses the budget up before the first request.** The reason names the model and `IRIS_PRICES`. Without that limit the cost becomes `None` at the first request without a price.
3. **`Meter` charges the requests the loop does not send**: it wraps the Provider for the summaries of the `ContextManager` and refuses them when the budget is used up, which the manager already takes as a summary that cannot be had. The loop charges its own.
4. **One budget for each Run.** A Conversation goes on over many Runs, and a budget used up never opens again: the commands give the loop a new one before each request (`AgentLoop.budget`).
5. **`Telemetry.record(run)` is the course's**; the commands add the request, the model and the cost, which `AgentRun` does not hold. A failure to record is a warning: the answer is shown all the same.
6. **Median and maximum of the duration are computed from the rows of the period**, in Python: few rows, and SQLite has no median.
7. **The page reads the list with its state, a Trace only when opened**: `GET /api/runs/{id}`.

## UI

preview: sketch accepted by delegation (the user asked to go on without questions; shown in the report).

```
 Esecuzioni
 Ultimi 7 giorni
 12 richieste   48.210 token   0,0312 $   durata mediana 6 s, massima 41 s

 Ricordami di chiamare il dentista                        23 dicembre 2026, 12:05
 Finita · 3 turni · 1.240 token · 4 s · 0,0009 $
 v Turno per turno
     Turno 1 · 520 token
       set_reminder  {"text": "Chiamare il dentista", ...}
       non riuscito: due_at needs an offset
     Turno 2 ...
 Continua a cercare finché non ti fermi                   23 dicembre 2026, 12:01
 Fermata al limite di turni · 4 turni · ...
```

- Cost unknown: `costo sconosciuto`; with some unknown in the summary: `0,0312 $ più 3 richieste senza prezzo`.
- Nothing yet: `Qui troverai quello che IRIS ha fatto per ogni richiesta, con tempi e costi.`

## Module design

### budget

`iris/harness/budget.py`: `RunBudget(max_tokens=None, max_cost=None, prices=None)` with `charge(usage, model)`, `snapshot()`, `stop(model)`; `BudgetSnapshot`, `BudgetExhausted`, `Price`, `Meter`. Safe from several threads. Callers: the loop, the commands, the judge of `06-verification-b`, later continuations and sub-agents. It hides prices, exact sums and when a budget is used up.

### telemetry

`iris/runtime/telemetry.py`: `Telemetry(db, user_id="local", clock=...)` with `record(run, *, request, model, cost)`, `summary(window)`, `latest(limit)`, `trace(prefix)`. Callers: the commands, the page, the suite of `06-verification-b`.

## Risks / Trade-offs

- [A budget is checked before a request, not during it] → the overrun is one request, as the course accepts.
- [The tokens of a Run leave out the summaries, its cost does not] → the README says so; `AgentRun` cannot change.
- [Traces hold personal data] → same file, Owner filter and file mode as the rest.
