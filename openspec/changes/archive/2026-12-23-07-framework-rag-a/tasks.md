# Tasks

## 1. app: the migration

- [x] 1.1 [app] Record the outcomes of the suite on the hand-written cycle; verify with `tests/test_equivalence.py`, green before the migration
  Covers: Framework behind the loop / Same outcomes of the suite (AC1)
- [x] 1.2 [app] Write `iris/harness/agent.py`, make `AgentLoop.run` delegate to it, pin the versions; verify with the tests of the loop unchanged and `tests/test_agent.py`
  Depends on: 1.1
  Covers: Framework behind the loop / Consumers untouched (AC2)
  Covers: Framework behind the loop / Claude in the loop
  Covers: Effects in the order proposed / Started together and backwards (AC17)
  Covers: Budget on the framework / Used up at the start (AC18)
  Covers: Budget on the framework / Used up by a summary (AC18)
  Covers: No outside tracing / Tracing asked for by the environment
- [x] 1.3 [app] Update `README.md` and `CLAUDE.md`; verify by running the demos and the page
  Depends on: 1.2
