# Tasks

## 1. app: what a Run spends

- [x] 1.1 [app] Write `iris/harness/budget.py`, read limits and prices in `iris/config.py`, and let `AgentLoop` and the summaries charge the budget; verify with `tests/test_budget.py`
  Covers: Spending of a Run / Sum done by hand (AC16)
  Covers: Spending of a Run / Summaries count
  Covers: Used up for good / Second charge from elsewhere (AC17)
  Covers: Model without a price / Limit in money (AC18)
  Covers: Model without a price / No limit in money (AC18)
  Covers: Run budget in the loop / Limit in money reached (AC16)
  Covers: Run budget in the loop / Budget shared and used up by another
  Covers: Spending limits and prices / Prices read
  Covers: Spending limits and prices / Value that cannot be read

## 2. app: what a Run leaves

- [x] 2.1 [app] Write `iris/runtime/telemetry.py` with its table, record each Run in `iris.agent_hello`, `iris.chat` and `iris.web`, and write `iris/demo_verifica.py`; update `README.md` and `CLAUDE.md`; verify with `tests/test_telemetry.py`, two Owners and a file reopened included
  Depends on: 1.1
  Covers: Every Run recorded / Recorded and found again
  Covers: Every Run recorded / File that cannot be written
  Covers: Every Run recorded / Two Owners
  Covers: Summary of a period / Only the period
  Covers: Summary of a period / Unknown cost
  Covers: Summary of a period / No Run
  Covers: Telemetry command / Summary and list
  Covers: Telemetry command / One Trace (AC7)
  Covers: Telemetry command / Identifier unknown or not enough
  Covers: Budget demo without a key / Budget in the demo (AC16, AC17, AC18)

## 3. app: the page

- [x] 3.1 [app] Serve the Runs and a Trace, draw the view `Esecuzioni` and the stop at the limit in money; verify with tests of the server and of the view, and with scripts in the browser at 1440 and 390 px
  Depends on: 2.1
  Covers: Runs in the page / A Run Turn by Turn (AC7)
  Covers: Runs in the page / Written while the page is open
  Covers: Runs in the page / Cost unknown
  Covers: Runs in the page / Nothing yet
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Views of the page / Unknown address
  Covers: Stops explained in Italian / Turn limit
  Covers: Stops explained in Italian / Model unreachable
  Covers: Stops explained in Italian / Context too large
  Covers: Stops explained in Italian / Limit in money
