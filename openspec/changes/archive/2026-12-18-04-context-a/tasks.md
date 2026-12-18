# Tasks

## 1. app: estimate, records and archive

- [x] 1.1 [app] Add `iris/harness/tokens.py` (`estimate(text)`, and the cost of a message, a call and a Tool declaration, as design.md says; never raises on unpaired surrogates) and `iris/schemas/context.py` with `Message`, `as_provider_dict`, `ContextPolicy` (validation included) and `ContextBudgetExceeded(needed, budget)`; verify with unit tests in `tests/test_tokens.py` and `tests/test_context_schemas.py` (field order and defaults, dictionaries equal to today's, `pinned` never in them, refused policies)
  Covers: Token estimate / Estimate of a text
- [x] 1.2 [app] Add `iris/harness/context_archive.py`: `ContextArchive(max_read_tokens=2000)` with `save`, `read` and `size`, references `arc-<n>`, lines split at 200 characters, reads cut within the cap with the closing note, `KeyError` and `ValueError` as design.md says; verify with unit tests in `tests/test_context_archive.py`, reading a long text to its end with no line lost or repeated
  Depends on: 1.1
  Covers: Reading the archive / Lines identical to the original (AC9)
  Covers: Reading the archive / Text on a single line (AC14)
  Covers: Bounded reads / Portion larger than the threshold (AC14)
  Covers: Explicit errors of the archive / Line past the end

## 2. app: tools

- [x] 2.1 [app] In `iris/tools/registry.py` replace every code point `U+D800`-`U+DFFF` of a successful output with `U+FFFD` (closes `iris-87i`, apart from its note on previews that change their arguments); verify with unit tests in `tests/test_registry.py`, one of them encoding the next request of a Turn in UTF-8
  Covers: Results that can always be sent / Result with an unpaired surrogate
- [x] 2.2 [app] Add `iris/tools/read_archive.py` (`SPEC` read-only, `make(archive)`, unknown reference as `ToolError`) and the optional `archive` of `build_registry(store, archive=None)`; verify with unit tests in `tests/test_read_archive.py`, and that `tests/test_tools.py` passes unchanged without an archive
  Depends on: 1.2
  Covers: Explicit errors of the archive / Unknown reference (AC13)
  Covers: Initial tools / Risk levels match the effects (AC2)

## 3. app: the context manager and the loop

- [x] 3.1 [app] Add `iris/harness/context_manager.py`: `ContextManager(system, policy, archive)` with `start`, `offer`, `build` (order of the Context, date line, always-present texts, extra items, budget) and `measures` (tokens, prefix reused, peak, total, one log line per request); verify with unit tests in `tests/test_context_manager.py` on hand-made Runs
  Depends on: 1.1
  Covers: One owner of the context / Context rebuilt from the turns (AC5)
  Covers: Stable prefix / Prefix identical in consecutive requests (AC12)
  Covers: Stable prefix / Date with the request
  Covers: Extra items / More items than the limit
  Covers: Extra items / Budget short with extra items
  Covers: Context budget / Tool declarations count
  Covers: Measures of the context / Prefix reused within a run
  Covers: Measures of the context / Tools withdrawn
- [x] 3.2 [app] In `iris/harness/context_manager.py` archive successful results above the threshold once per Run, Turn and position, with the Excerpt of design.md in their place and the whole result kept when saving fails; verify with unit tests in `tests/test_context_manager.py`, a failing archive included
  Depends on: 1.2, 3.1
  Covers: Oversized results leave the context / Result at the threshold
  Covers: Failed archiving changes nothing / Archive that fails
- [x] 3.3 [app] Rebuild `iris/harness/loop.py` on the manager: the constructor takes it instead of the system text, no message list in the loop, one helper for both requests, `ContextBudgetExceeded` as an `error` Run, or as `denied` with the fixed answer after a Denial; adapt `iris/demo_ciclo.py`, the Live tests of the loop and the construction in the tests that build a loop, and move `iris/agent_hello.py` to the new constructor with the date left to the manager; verify with `tests/test_loop.py` (new tests for budget, Excerpt, policy and one archived copy over a whole Run) and the full suite
  Depends on: 2.2, 3.2
  Covers: The loop pursues a request / Task of two steps (AC1)
  Covers: The loop pursues a request / Earlier turns stay in the conversation
  Covers: The loop pursues a request / Answer without calls at once
  Covers: Context over budget in a run / Budget exceeded at the first request (AC8)
  Covers: Context over budget in a run / Budget exceeded after some turns
  Covers: Context over budget in a run / Budget exceeded after a denial
  Covers: Context budget / Minimum over budget (AC8)
  Covers: Context policy / Policy changes the behaviour (AC6)
  Covers: Oversized results leave the context / Excerpt instead of the result (AC9)
  Covers: Oversized results leave the context / Archived once (AC14)

## 4. app: configuration, commands and live run

- [x] 4.1 [app] In `iris/config.py` add `context_max_tokens` and `max_tool_result_tokens` to `Settings`, read from `IRIS_CONTEXT_MAX_TOKENS` and `IRIS_MAX_TOOL_RESULT_TOKENS` with the `ConfigError` of the other limits (and `at least 500` for the second); document them in `.env.example`, `README.md` and `CLAUDE.md`; verify with unit tests in `tests/test_config.py`
  Covers: Limits of the context / Default context limits
  Covers: Limits of the context / Context limits from the environment
  Covers: Limits of the context / Invalid context limit
- [x] 4.2 [app] In `iris/agent_hello.py` build policy, Archive, sixth Tool and manager from the settings, and add the measures to `--verbose` and to the JSON of `--trace` under `context`; document them in `README.md`, and the new fixed contracts and module names in `CLAUDE.md`; verify with tests in `tests/test_agent_hello.py`, and that `tests/test_tools_hello.py` passes unchanged
  Depends on: 3.3, 4.1
  Covers: Pursue a request / Task completed
  Covers: Pursue a request / Context over budget
  Covers: Measures of the context in a run / Verbose measures
  Covers: Measures of the context in a run / Measures in the trace
  Covers: Measures of the context in a run / No measures by default
  Covers: Initial tools / Reading tool only in the agent loop
- [x] 4.3 [app] Add `iris/demo_contesto.py` with `archivio` and `budget` as design.md describes; document it in `README.md` and `CLAUDE.md`; verify with tests in `tests/test_demo_contesto.py`
  Depends on: 3.3
  Covers: Context demo without a key / Archive shown
  Covers: Context demo without a key / Budget error shown
- [x] 4.4 [app] Add a Live run in `tests/live/` (marked `live`, per Provider with credentials) where the model finds a detail in the middle of an archived result, recording outcome, estimated and reported tokens in `docs/live-runs.md` when run; verify that the default test run deselects it and `-m live --collect-only` lists it
  Depends on: 4.2
  Covers: Live run of the archive / Live archive run stays out of the tests

## Workflow follow-up

- At `/mra-track`, attach `iris-87i` to the epic; its note on previews that change their arguments stays open as an issue of its own.
- Run the course's contract tests (`materiali/L11-materiali/04_context/tests/contratti/`) only after the verify of `04-context-b`: the reference solution holds both halves.
- Run the Live run when credentials exist (`iris-aex.1.26`).
