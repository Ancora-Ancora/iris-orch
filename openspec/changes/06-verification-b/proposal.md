# Proposal

## Why

IRIS can say "done" after an action that failed, and whether it works is still judged by eye. A declaration of completion must be checked against what happened, and a small suite of cases must tell, with numbers, whether result and path are right. Source: `materiali/L13-materiali/spec-06_verification.md` (R1–R5, R8–R13; AC1–AC6, AC8–AC15), after `06-verification-a`.

## What Changes

- A completion marker the model writes when it has finished, never shown to the person, and a Verifier that believes it only after evidence, registered checks and, where declared, a judge with a rubric.
- Evaluation cases in `evals/`, on the result and on the path; a suite run with one command, without network or, asked for, with the real model.
- A report for each run of the suite, with the trace of every case (ADR-0013).
- `iris.agent_hello --verify`; `iris.demo_verifica percorso` and `completamento`.
- Menu entry `Valutazioni`: the reports, read only.

## Capabilities

### New Capabilities
- `completion-check`: goal, marker, evidence, checks, rubric judge, three outcomes
- `evaluation`: cases, expectations, suite, reports

### Modified Capabilities
- `cli`: suite command, `--verify`, demos
- `web-app`: the view `Valutazioni`

## Impact

- Code repo `app` only; no new dependency. `AgentRun`, `StopReason` and `AgentLoop` do not change.
- Out of scope: hostile cases, giving the feedback back to the model, going on until complete, weights and thresholds in rubrics, comparing models, starting the suite from the page.
