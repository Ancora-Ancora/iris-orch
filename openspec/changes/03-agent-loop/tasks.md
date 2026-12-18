# Tasks

## 1. app: Run record and shared step

- [ ] 1.1 [app] Add `iris/schemas/run.py` with `StopReason`, `Turn`, `AgentRun` (course fields, then `Turn.usage`, `Turn.finish_reason`, `AgentRun.stop_detail` per ADR-0007; in-progress fields optional as design.md says) and `run_as_dict(run)`; verify with unit tests in `tests/test_run.py` (field order and defaults, frozen, StopReason values, JSON-ready dict with ISO times and offset)
- [ ] 1.2 [app] In `iris/harness/tool_turn.py` extract `handle_calls(calls, finish_reason, registry, gate)` as the only caller of `registry.execute`, give `Outcome` its `message` and `line`, and rebuild `run_turn` on it with unchanged behaviour; verify that `tests/test_tool_turn.py` and `tests/test_tools_hello.py` pass unchanged, with new unit tests for `handle_calls` and the source-scan test naming the new function
- [ ] 1.3 [app] Add `iris/harness/scripted.py` with `ScriptedProvider(steps)` (plays answers or raises the `ProviderError`s it is given, records each request and the tools offered) and `FakeClock(start, step)` with `advance(seconds)`; verify with unit tests in `tests/test_scripted.py`

## 2. app: the agent loop

- [ ] 2.1 [app] Add `iris/harness/turn_controller.py`: `TurnController(max_turns=8, max_seconds=None, max_tokens=None, clock=local_now)`, `check(run) -> Stop | None` (order turns, time, tokens; detail `limit of N turns|seconds|tokens`), `should_continue(run)` as `check(run) is None`, `ValueError` below 1; verify with unit tests in `tests/test_turn_controller.py` using `FakeClock`
  Depends on: 1.1, 1.3
- [ ] 2.2 [app] Add `iris/harness/loop.py`: `AgentLoop(provider, registry, gate, system, *, controller=None, on_turn=None).run(user_message)` with accumulated messages, calls through `handle_calls`, limits checked before every request, completed Runs, `run_id`, times from the controller's clock, usage per Turn and in total, `on_turn` after each Turn (its errors logged and ignored); verify with unit tests in `tests/test_loop.py` on `ScriptedProvider` and `FakeClock`
  Depends on: 1.2, 2.1
  Covers: The loop pursues a request / Task of two steps (AC1)
  Covers: The loop pursues a request / Earlier turns stay in the conversation
  Covers: The loop pursues a request / Answer without calls at once
  Covers: Calls of a turn / Critical call proposed inside the loop (AC5)
  Covers: Calls of a turn / Failing tool inside the loop
  Covers: Calls of a turn / Truncated answer with calls
  Covers: Limits of a run / The loop always stops (AC2)
  Covers: Limits of a run / Calls of the last turn run
  Covers: Limits of a run / Time limit with a simulated clock (AC3)
  Covers: Limits of a run / Token limit with simulated usage (AC3)
  Covers: Limits of a run / Time and tokens off by default
  Covers: Trace of a run / Trace rebuilds the run (AC4)
  Covers: Trace of a run / Distinct runs (AC8)
  Covers: Trace of a run / Times from the injected clock
- [ ] 2.3 [app] In `iris/harness/loop.py` add the Denial path (one more request without Tools, skipped only past the time or token limit, fixed answer on failure or blank text), the program-written answers of design.md, provider failures as `error` Runs and answers without calls that are incomplete as `error` Runs with the partial text; verify with unit tests in `tests/test_loop.py`, one per Stop reason
  Depends on: 2.2
  Covers: Calls of a turn / Calls after a denied one
  Covers: Stop reasons / Every stop reason reachable (AC3)
  Covers: Denial inside the loop / Denied action is declared not done (AC6)
  Covers: Denial inside the loop / Denial at the last allowed turn
  Covers: Denial inside the loop / Final request after a denial fails
  Covers: Final answer written by the program / Stopped by the turn limit
  Covers: Final answer written by the program / Answer without text
  Covers: Unrecoverable errors / Provider fails at the third turn
  Covers: Unrecoverable errors / Truncated answer without calls
- [ ] 2.4 [app] Prove that the loop decides nothing on the request's content and that degenerating models are stopped: the same request with two scripted models proposing different Tools, a model repeating the same call and one alternating two Tools, both stopped as `max_turns` with an honest final answer (the reproducible part of exercise 2); verify with tests in `tests/test_loop_degenerate.py`
  Depends on: 2.3
  Covers: The model proposes, the loop decides / Same request, different proposals (AC7)
  Covers: Limits of a run / The loop always stops (AC2)

## 3. app: configuration and identity

- [ ] 3.1 [app] In `iris/config.py` add `max_turns`, `max_seconds`, `max_tokens` to `Settings`, read from the command-line keys and `IRIS_MAX_TURNS`, `IRIS_MAX_SECONDS`, `IRIS_MAX_TOKENS` with the existing precedence and the `ConfigError` of design.md; document them in `.env.example` and `README.md`; verify with unit tests in `tests/test_config.py`
  Covers: Limits of a run / Default limits
  Covers: Limits of a run / Limits from the environment
  Covers: Limits of a run / Invalid limit
- [ ] 3.2 [app] Add to the *Boundaries* of `SOUL.md` the two rules on tasks of several steps and on not repeating a failing Tool or a fruitless search; verify with `tests/test_identity_files.py`
  Covers: Personal-mode identity / SOUL.md declares its current limits
  Covers: Personal-mode identity / SOUL.md holds with and without tools
  Covers: Personal-mode identity / SOUL.md for tasks of several steps

## 4. app: commands and live runs

- [ ] 4.1 [app] Add `iris/agent_hello.py` (options, a line per Turn, `stop:` line, `--trace` JSON, `--verbose` with `run_id`, effects, exit codes) and move the effect printing from `tools_hello` into a function both import, same text; document the command in `README.md`; verify with tests in `tests/test_agent_hello.py` on a fake provider
  Depends on: 2.3, 3.1
  Covers: Pursue a request / Task completed
  Covers: Progress of a run / Lines of a run
  Covers: Exit code of a run / Run stopped by a limit
  Covers: Exit code of a run / Run ended by a provider failure
  Covers: Exit code of a run / Invalid limit on the command line
  Covers: Options of the run command / Trace of the run
  Covers: Options of the run command / Turn limit from the command line
  Covers: Options of the run command / Deny without asking in a run
- [ ] 4.2 [app] Add `iris/demo_ciclo.py` with the default scenario, `limite`, `diniego`, `errore`, `tempo`, `costo` and `chiedi` as design.md describes; document it in `README.md`; verify with tests in `tests/test_demo_ciclo.py`
  Depends on: 2.3
  Covers: Loop demo without a key / Two-step task shown
  Covers: Loop demo without a key / Each stop reason shown
  Covers: Loop demo without a key / Question to the person in the loop demo
- [ ] 4.3 [app] Add Live runs in `tests/live/` (marked `live`, per Provider with credentials) for a two-step task and a denied message inside the loop, recording outcome and trace in `docs/live-runs.md` when run; verify that the default test run deselects them and `-m live --collect-only` lists them
  Depends on: 4.1
  Covers: Live runs of the loop / Live loop runs stay out of the tests

## Workflow follow-up

- After `/mra-verify` passes, run the course's contract tests (`materiali/L10-materiali/03_agent_loop/tests/contratti/`) against our code and report the differences.
- Run the Live runs when credentials exist (`iris-aex.1.26`), including exercise 2 on a real model.
