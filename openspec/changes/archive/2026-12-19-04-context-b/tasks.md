# Tasks

## 1. app: records, settings and pure functions

- [x] 1.1 [app] In `iris/schemas/context.py` add `Handoff(goal, done, pending, artifacts, archive_ref)`, the fields `compactions`, `restarts` and `summaries` of `ContextMeasures` with `measures_as_dict`, and the shared prefix of the budget error; verify with unit tests in `tests/test_context_schemas.py`
- [x] 1.2 [app] Add `iris/harness/compaction.py` with the pure functions of design.md: groups, split into replaced, Protected and recent messages, rendering for the Archive, texts of summary and Handoff, instructions of the two summary requests; verify with unit tests in `tests/test_compaction.py`
  Depends on: 1.1
  Covers: Recent messages and whole groups / Pending group (AC7)
- [x] 1.3 [app] In `iris/config.py` add `compact_threshold` and `keep_recent`, and the override of `context_max_tokens` from the command line; document the settings in `.env.example`, `README.md` and `CLAUDE.md`; verify with unit tests in `tests/test_config.py`
  Covers: Settings of compaction / Default compaction
  Covers: Settings of compaction / Compaction from the environment
  Covers: Settings of compaction / Invalid compaction setting

## 2. app: the context manager

- [x] 2.1 [app] In `iris/harness/context_manager.py` add `keep`, the `risk` parameter, the rendering of the whole Conversation with Protected Turns, and the measures over the Conversation; verify with unit tests in `tests/test_context_manager.py` and the unchanged tests of the loop
  Depends on: 1.1
  Covers: Conversation of several runs / Second request sees the first
  Covers: Conversation of several runs / Answer written by the program
  Covers: One owner of the context / Context rebuilt from the turns (AC5)
  Covers: Measures of the context / Prefix reused within a run
  Covers: Measures of the context / Tools withdrawn
  Covers: Measures of the context / Prefix reused across runs
  Covers: Oversized results leave the context / Excerpt instead of the result (AC9)
  Covers: Oversized results leave the context / Archived once (AC14)
  Covers: Oversized results leave the context / Result at the threshold
  Covers: Oversized results leave the context / Oversized result of a critical call
- [x] 2.2 [app] Add the `complete` parameter, `should_compact`, `compact` and the checkpoint used by `build`, with archive first, references, refused summaries and no retry on the same part; verify with unit tests in `tests/test_context_compaction.py`, a failing Archive and a failing model included
  Depends on: 1.2, 2.1
  Covers: Protected content / Marked message after a compaction (AC3)
  Covers: Protected content / Critical action after a compaction
  Covers: Protected content / Several calls in a protected turn (AC7)
  Covers: Compaction / Compaction switched off
  Covers: Recent messages and whole groups / Recent messages identical (AC11)
  Covers: Recent messages and whole groups / Group across the limit (AC7)
  Covers: Compaction loses nothing / Detail missing from the summary (AC10)
  Covers: Compaction loses nothing / References of earlier summaries
  Covers: Compaction loses nothing / Archive that fails during a compaction
  Covers: Failed summary / Model unreachable during a summary
  Covers: Failed summary / Summary cut short
  Covers: One owner of the context / Built again after a compaction
- [x] 2.3 [app] Add `restart` and its use in `build`: clean Context, Handoff from the records of all Runs, estimate of what is left, refusals; adapt the budget tests of `tests/test_loop.py` to a clean Context that does not fit; verify with unit tests in `tests/test_context_restart.py` and whole Runs in `tests/test_loop.py`, with `iris/harness/loop.py` unchanged
  Depends on: 2.2
  Covers: Restart from a clean context / Compaction is not enough (AC15)
  Covers: Restart from a clean context / Run goes on after a restart
  Covers: Restart from a clean context / Clean context over the budget (AC17)
  Covers: Restart from a clean context / Call still pending (AC17)
  Covers: Handoff / Only real actions (AC16)
  Covers: Handoff / Actions of earlier requests
  Covers: Handoff / Restart without the model's estimate
  Covers: Measures of the reductions / Summaries outside the run's limit
  Covers: Context budget / Minimum over budget (AC8)
  Covers: Context budget / Tool declarations count
  Covers: Context over budget in a run / Budget exceeded at the first request (AC8)
  Covers: Context over budget in a run / Budget exceeded after some turns
  Covers: Context over budget in a run / Budget exceeded after a denial
- [x] 2.4 [app] Add `iris/harness/sample.py`, the sample Conversation of 30 exchanges with its scripted model and simulated summary; verify with tests in `tests/test_long_conversation.py` that run it with compaction off and on
  Depends on: 2.3
  Covers: Compaction / Thirty exchanges within the budget (AC1)
  Covers: Compaction / Instruction and facts kept (AC2)
  Covers: Measures of the reductions / Compaction off and on compared (AC4)

## 3. app: commands, identity and documents

- [x] 3.1 [app] In `iris/agent_hello.py` pass `complete`, `risk` and the new settings, extend the measures of `--verbose` and `--trace`, print the warning about close limits; document it in `README.md`, and the new fixed contracts and module names in `CLAUDE.md`; verify with tests in `tests/test_agent_hello.py`
  Depends on: 1.3, 2.3
  Covers: Measures of the context in a run / Verbose measures
  Covers: Measures of the context in a run / Measures in the trace
  Covers: Measures of the context in a run / No measures by default
  Covers: Warnings about the context / Restart shown without options
  Covers: Warnings about the context / Failed summary shown
  Covers: Budget and threshold too close / Threshold above half the budget
  Covers: Budget and threshold too close / Default values
- [x] 3.2 [app] Add `iris/chat.py` as design.md describes, sharing with `agent_hello` what both print; document it in `README.md` and `CLAUDE.md`; verify with tests in `tests/test_chat.py`, a pipe and an interruption during a Run included
  Depends on: 3.1
  Covers: Chat with IRIS / Second request builds on the first
  Covers: Chat with IRIS / Chat goes on after an error
  Covers: Chat with IRIS / Input that is not a terminal
  Covers: Marks and commands of the chat / Protected message
  Covers: Marks and commands of the chat / Measures on request
  Covers: Marks and commands of the chat / Unknown command
  Covers: End of the chat / Effects at the end
  Covers: End of the chat / Interrupted while working
  Covers: End of the chat / Interrupted at the approval question
  Covers: Options of the chat / Tight budget
  Covers: Options of the chat / Measures after every answer
  Covers: Budget that cannot be met in the chat / Too much protected content
- [x] 3.3 [app] Update `SOUL.md` on the memory of the current Conversation and the Archive; verify with the tests of the identity file in `tests/test_identity_files.py`
  Covers: Personal-mode identity / SOUL.md declares its current limits
  Covers: Personal-mode identity / SOUL.md holds with and without tools
  Covers: Personal-mode identity / SOUL.md for tasks of several steps
  Covers: Personal-mode identity / SOUL.md for a long conversation
- [x] 3.4 [app] In `iris/demo_contesto.py` add the default comparison and `ripartenza`; write `docs/context.md` with what is protected and why, the table and the point where the first fact is lost; update `README.md`; verify with tests in `tests/test_demo_contesto.py`, one of them comparing the document's table with the demo's output
  Depends on: 2.4
  Covers: Context demo without a key / Compaction compared
  Covers: Context demo without a key / Archive shown
  Covers: Context demo without a key / Restart shown
  Covers: Context demo without a key / Budget error shown
- [x] 3.5 [app] Add a Live run in `tests/live/` (marked `live`, per Provider with credentials) that holds the sample Conversation with a tight budget, and describe in `docs/live-runs.md` what to record, cached tokens included when the provider reports them; verify that the default test run deselects it and `-m live --collect-only` lists it
  Depends on: 2.4
  Covers: Live run of a long conversation / Live conversation stays out of the tests

## Workflow follow-up

- After verify, run the course's contract tests (`materiali/L11-materiali/04_context/tests/contratti/`) on our code and compare with the reference solution, for `04-context-a` too.
- Run the Live run when credentials exist (`iris-aex.1.26`).
