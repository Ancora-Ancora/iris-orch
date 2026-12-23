# Tasks

## 1. app: is it really done

- [x] 1.1 [app] Write `iris/verification/goal.py` and `verifier.py`, take the marker away wherever an answer is shown; verify with `tests/test_verification.py`
  Covers: Declaration of completion / Marker only in a Tool result (AC11)
  Covers: Declaration of completion / Answer shown (AC15)
  Covers: Three outcomes / No marker (AC10)
  Covers: Three outcomes / Stopped at a limit (AC10)
  Covers: Evidence in the Run / Failed call (AC9)
  Covers: Evidence in the Run / Failed, then done
  Covers: Registered checks / Failed check stops before the judge (AC12)
  Covers: Judgement on a rubric / One criterion of three (AC13)
  Covers: Judgement on a rubric / All passed (AC13)
  Covers: Judgement on a rubric / Criteria not those asked
  Covers: The judge spends the budget of the Run / Charged (AC14)
  Covers: The judge spends the budget of the Run / Budget used up (AC14)

## 2. app: the suite

- [x] 2.1 [app] Write `iris/schemas/eval.py`, `iris/runtime/verification.py`, `cases.py`, `reports.py` and `evals/`; verify with `tests/test_evaluation.py`
  Depends on: 1.1
  Covers: Evaluation cases / Expectation that cannot be checked (AC5)
  Covers: Evaluation of result and path / Right answer, wrong path (AC2)
  Covers: Evaluation of result and path / Judge used through the rubric
  Covers: Suite and report / Sums (AC6)
  Covers: Suite and report / One case breaks
  Covers: Cases of the project / Memory across Conversations (AC3)
  Covers: Cases of the project / Choice of the Tool (AC4)
  Covers: Reports kept apart / Two runs
  Covers: Reports kept apart / From a line to its Trace
- [x] 2.2 [app] Write the command, `iris.agent_hello --verify` and the scenarios of `iris/demo_verifica.py`; update `README.md` and `CLAUDE.md`; verify with tests of the commands
  Depends on: 2.1
  Covers: Suite command / Without network (AC1, AC8)
  Covers: Suite command / Broken case
  Covers: Suite command / Live (AC8)
  Covers: Verification of a request / Declared but not done
  Covers: Verification demos without a key / Demos (AC2, AC9, AC12, AC13)

## 3. app: the page

- [x] 3.1 [app] Serve the reports and draw the view; verify with tests of the server and of the view, and with scripts in the browser at 1440 and 390 px
  Depends on: 2.2
  Covers: Evaluations in the page / Result and path apart (AC2)
  Covers: Evaluations in the page / No report yet
  Covers: Evaluations in the page / Report written while the page is open
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Views of the page / Unknown address
