# Proposal

## Why

IRIS spends money and time at every request and nobody sees how much. Before judging whether it does the right thing (`06-verification-b`), what it did must be measurable and open to inspection. Source: `materiali/L13-materiali/spec-06_verification.md` (R6, R7, R14, R15; AC7, AC16, AC17, AC18), after `05-memory-b`.

## What Changes

- A Run budget in tokens and in money, off by default, shared by whoever spends for the Run; once used up it stays used up.
- Prices from the configuration; a model without a price has an unknown cost, never zero.
- Every finished Run is recorded in the local file with its Trace (ADR-0012); a command shows the summary of a period and one Trace.
- Menu entry `Esecuzioni`: the last seven days in numbers, the latest Runs, and each one Turn by Turn.
- `python -m iris.demo_verifica budget`.

## Capabilities

### New Capabilities
- `run-budget`: what a Run may spend, prices, exhaustion
- `telemetry`: recorded Runs, summary of a period, Traces

### Modified Capabilities
- `agent-loop`: the budget checked before each request
- `configuration`: limits of spending and prices
- `cli`: the telemetry command, the demo
- `web-app`: the view `Esecuzioni`

## Impact

- Code repo `app` only; one more table in the file of ADR-0010; no new dependency.
- Requests, answers and results of Tools stay on disk, in clear, also for Conversations never saved.
- Out of scope: the evaluation suite, the completion check and the judge (`06-verification-b`); quotas for sub-agents; prices read from the vendor.
