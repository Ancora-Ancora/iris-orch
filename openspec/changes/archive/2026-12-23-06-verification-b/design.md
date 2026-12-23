# Design

## Context

`AgentRun` holds Turns, outcomes and Stop reason; `run_as_dict` writes it; `Meter` charges a `RunBudget`; `parse_with_retry` gives a validated object; `ScriptedProvider` plays a model. Decisions: ADR-0013, `GLOSSARY.md` (Goal, Completion marker, Verification, Evaluation case).

## Goals / Non-Goals

**Goals:** the course's contracts as declared; the suite independent of how the loop is made, since `07-framework-rag` replaces it.

**Non-Goals:** acting on a Verification: `Verifier` judges and nothing else.

## Decisions

1. **The marker is asked for only when it is checked.** `with_marker(identity)` adds one paragraph to the identity; `--verify` and the suite use it. Everyday requests stay as they are: a chat answer is not a task. Every place that shows an answer takes the marker away (`without_marker`), since a model may write it anyway; `final_message` keeps it.
2. **The Stop reason comes before the marker**: a Run not `completed` is incomplete whatever it says.
3. **Three levels, stopping at the first that fails**: evidence, registered checks (all of them), judge. A check that raises is a failed check. A rubric without a judge, a judge that cannot be paid, reached or read, is a failed verification: never completed by default.
4. **Evidence is by Tool name**: a call denied or failed needs a later success of the same Tool in the same Run.
5. **The judge receives goal, answer and trace as one JSON document in the message of the user**, with the instruction in the system message to treat it as data. The code compares the criteria answered with those asked, and computes the total.
6. **An expectation belongs to the result or to the path by its name.** Result: `contains`, `not_contains`, `stop_reason`, `outcome` (of the verification), `judge`. Path: `tools_used`, `tools_not_used`, `tools_order`, `max_turns`, `results_contain`. Any other name is an error when the case is read. The score is the share met. The Tools named must exist.
7. **`EvalCase` is the course's; what only the file holds stays in `CaseFile`**: `script` (the answers of the simulated model), `before` (earlier Conversations, each a new program on the same file), `approve`. Also `verdicts`, of the simulated judge: they serve only their case. Each case is judged on the budget of its own Run (`CaseEvaluator`).
8. **Every case runs on its own temporary file and store.** `EvalSuite` receives a function from a case to its Run, so it knows nothing of loop, provider or file. A case whose Run cannot be had fails, with the reason, and the others go on.
9. **One report for each run of the suite, never overwritten** (ADR-0013): `reports/<instant>-<simulated|live>.json`, with model, versions, cases as they were, every outcome and Run. `--live` is the only way to the real model.
10. **The page reads the reports and does not start the suite**: a live run spends money and lasts minutes.

## UI

preview: sketch, accepted by delegation. It reuses the pattern of `Esecuzioni`.

```
 Valutazioni
 Le prove fatte con: python -m iris.runtime.verification

 v 6 casi superati su 6                                   23 dicembre 2026, 14:05
   Modello simulato, 1.240 token, 4 s
     Superato  02-memoria-tra-sessioni
     Non superato  03-scelta-strumento  (punteggio 0,50)
       Risultato superato, percorso non superato
       tools_used: recall was not used
```

- Nothing yet: `Qui troverai i risultati delle prove di IRIS.`

## Module design

### verification

`iris/verification/goal.py` (types, marker) and `verifier.py`: `Verifier(judge=None).verify(goal, run)`, `RubricJudge(provider, budget=None, model="").grade(goal, run)`. Callers: `agent_hello`, the suite, later the continuation until complete and the sub-agents. It hides the order of the levels and the prompt of the judge.

### evaluation

`iris/schemas/eval.py` (`EvalCase`, `EvalResult`, `SuiteReport`), `iris/runtime/verification.py`: `Evaluator(judge=None).evaluate(case, run)`, `EvalSuite(run_case, evaluator=None).run(cases)`; `iris/runtime/cases.py`: reading the files and running one case; `iris/runtime/reports.py`: writing and reading reports. The seam is `run_case(EvalCase) -> AgentRun`.

## Risks / Trade-offs

- [A simulated model proves the harness, not the model] → the report says which one it was; the live suite is separate.
- [Evidence by name takes a success on another note as a repair] → registered checks are for that.
- [A report holds what the model wrote] → invented data of the cases only, git-ignored.
