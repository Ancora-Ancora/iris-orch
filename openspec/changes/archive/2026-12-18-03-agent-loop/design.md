# Design

## Context

See proposal.md - Why. `iris-app` already has what a Run stands on:
- `LLMProvider.complete(messages, tools=None) -> LLMResponse`, with tool calls, usage and finish reason; both Providers translate calls and outcomes, and Claude rebuilds a minimal tool list when a request after calls carries none;
- `ToolRegistry`, `ApprovalGate` (ADR-0006) and `iris/harness/tool_turn.py`, whose private `_handle` holds the order that keeps a critical call safe (finish reason, at most 8 calls, `registry.check`, gate, `execute`) and is the only caller of `registry.execute` (a test scans the package);
- `iris/harness/now.py` (`local_now`, `date_line`), the `Store` snapshots used for the effects, `tests/fakes.py` with a `FakeProvider` that plays a list of answers.

The course fixes `AgentLoop.run(user_message) -> AgentRun`, `TurnController.should_continue(run) -> bool` and the fields of `StopReason`, `Turn` and `AgentRun` (`materiali/L10-materiali/spec-03_agent_loop.md`, *Contratti*); constructors are free. ADR-0007 adds `Turn.usage`, `Turn.finish_reason` and `AgentRun.stop_detail`, last and with defaults.

## Goals / Non-Goals

**Goals:**
- The rule that keeps critical calls safe stays in one place, used by the single Turn and by the loop.
- The Run record is plain data, so the later evaluation, memory and framework steps read it without the loop.
- Every Stop reason is testable with a scripted model and a fake clock, without network.

**Non-Goals:**
- No change to `run_turn`'s behaviour, `tools_hello`, the registry, the gate or the Providers.
- No pluggable limits, no event stream, no replaceable message building (see Module design, Rejected).
- No change to `llm_hello` for truncated answers (`iris-r87` is closed for the loop only).

## Decisions

- **Shared step in `tool_turn.py`.** `_handle` and the per-call loop become `handle_calls(calls, finish_reason, registry, gate) -> tuple[Outcome, ...]`, still the only caller of `registry.execute`; the source-scan test keeps its rule, renamed to that function. `Outcome` gains `message` (the `tool` message for the model, the text it has today) and `line` (`<name>: done|denied|failed`). `run_turn` becomes: complete with tools, `handle_calls`, complete without tools, with the same answers and log lines as today. Alternative: a copy of the rules in the loop. Rejected: two orders to keep aligned (grill D2).
- **In-progress run.** `should_continue` takes an `AgentRun`, but a Run in progress has no final answer, Stop reason or end yet. `final_message`, `stop_reason` and `ended_at` are typed optional and are `None` only while the Run is in progress; a Run returned by `run` always has all three. Alternative: a separate progress type. Rejected: it changes the type the fixed signature takes.
- **One clock.** The clock lives in the `TurnController` (default `local_now`); the loop reads `started_at`, `ended_at` and the elapsed time from it, so a test injects one fake clock and the time limit and the trace agree.
- **Limits checked before each request.** Order of checks when several are reached at once: turns, then time, then tokens. Tokens are input plus output of every request of the Run so far. A request already sent is never interrupted, so time and tokens may pass their limit by one request.
- **Denial.** A Turn with at least one Denial is followed by one request with the accumulated conversation and `tools=None`, recorded as a Turn (the calls the model proposes there are traced and never run); its text is the final answer and the Run stops as `denied`. It is skipped when `check_budget` reports `max_time` or `max_cost`; `max_turns` does not skip it. On a failure or a blank text: the fixed answer `The action was not performed: it was not approved.` followed by the outcome lines; a failure is logged as a warning.
- **Program-written answers**, English, first line then `What happened:` and one `Outcome.line` per call of the Run (or `No action was taken.`):
  - limits: `I stopped before finishing: the limit of 8 turns was reached.` (`... of 60 seconds ...`, `... of 1000 tokens ...`);
  - provider failure: `I stopped before finishing: the model could not be reached.`;
  - incomplete answer: `I stopped before finishing: the model's answer was incomplete (finish reason length).`, then the visible partial text, if any, then the lines;
  - completed without visible text: today's `The model gave no answer text. What happened:` text.
- **Stop detail.** Limits: `limit of 8 turns`, `limit of 60 seconds`, `limit of 1000 tokens`; error: the failure in one line (`one_line`); incomplete answer: `the model's answer was incomplete (finish reason length)`; `None` for completed and denied.
- **Errors.** `run` catches `ProviderError` only and turns it into an `error` Run. Any other exception is a bug of the program and propagates; `KeyboardInterrupt` always propagates.
- **`StopReason`** is a `StrEnum` with the values `completed`, `max_turns`, `max_time`, `max_cost`, `error`, `denied`: these are the words printed by `stop:` and in the trace.
- **`run_id`** is `str(uuid.uuid4())`.
- **Limit settings.** `Settings` gains `max_turns: int` (8), `max_seconds: int | None`, `max_tokens: int | None`, read by `load_settings` from the command-line keys `max_turns`, `max_seconds`, `max_tokens` and the `IRIS_MAX_*` variables with the existing precedence; a non-integer or a value below 1 raises `ConfigError("IRIS_MAX_TOKENS must be a whole number greater than 0")`. argparse takes the options as strings, so the check is one place.
- **`agent_hello`.** Built like `tools_hello`: settings, provider, identity, a new `Store`, `build_registry`, the gate (`deny_all` with `--nega`), the system text `identity + "\n\n" + date_line(now)`. `on_turn` prints `turn N: <line>, <line>` or `turn N: answer`. After the Run: `stop: <reason>` (`stop: error (<detail>)` with a detail), `[run_id=...]` with `--verbose`, the JSON trace with `--trace`, then the effects. The effect printing moves from `tools_hello` to a function both commands import, same text.
- **Trace as JSON.** `run_as_dict(run) -> dict` in `iris/schemas/run.py`: datetimes as ISO 8601 with offset, the Stop reason as its value, calls with their raw arguments.
- **Scripted model and fake clock** in `iris/harness/scripted.py`, for `demo_ciclo` and the tests, not imported by the rest of the package: `ScriptedProvider(steps)` plays `LLMResponse`s or raises the `ProviderError`s it is given, recording each request; `FakeClock(start, step)` returns `start` and then advances by `step` at every reading, with `advance(seconds)`.
- **`demo_ciclo` scenarios.** Default: search then note then answer. `limite`: a model that always asks for a search, turn limit 3. `diniego`: a message denied by a simulated answer `n`. `errore`: a note, then a `ProviderError`. `tempo`: limit 60 seconds, the clock advancing 45 seconds per reading. `costo`: limit 1000 tokens, 600 tokens per answer. `chiedi`: a message, the person really asked through `ask_on_terminal`. Each prints the tools offered and the roles of each request, each Turn line, the Stop reason and the final answer.
- **Live runs** in `tests/live/`, marked `live`, one per Provider for the two-step task and the denied message, recorded in `docs/live-runs.md` with their trace.

## Contract

N/A - no dependent repos touched.

## Module design

### iris/schemas/run

- **Interface**: `StopReason(StrEnum)`; `Turn(index, proposed_calls: list[ToolCall], results: list[ToolResult], message: str | None, usage: Usage = Usage(0, 0), finish_reason: str = "stop")`, `index` from 1, `results` aligned with `proposed_calls`; `AgentRun(run_id, turns, final_message: str | None, stop_reason: StopReason | None, usage: Usage, started_at: datetime, ended_at: datetime | None, stop_detail: str | None = None)`, frozen, `usage` the sum of the Turns'. `run_as_dict(run) -> dict` for the trace.
- **Seam**: none; plain data shared by the loop and its later replacements.
- **Rejected**: convenience properties on the record (`ok`, `outcomes`): the course record stays data; callers compute them.
- **Callers**: the loop, `agent_hello`, `demo_ciclo`; later the evaluation suite (by `run_id`), memory, the framework steps.

### iris/harness/turn_controller

- **Interface**: `TurnController(max_turns: int = 8, max_seconds: int | None = None, max_tokens: int | None = None, clock: Callable[[], datetime] = local_now)`; `ValueError` for a limit below 1. `check(run) -> Stop | None` with `Stop(reason: StopReason, detail: str)`, pure, order turns, time, tokens; `should_continue(run) -> bool` is `check(run) is None`; `check_budget(run) -> Stop | None`, pure, only time then tokens; `check` uses it after the turn check, and the loop uses it alone to decide the request after a Denial; `clock` readable by the loop.
- **Seam**: the clock (`local_now`, `FakeClock`).
- **Rejected**: limits as pluggable objects with a protocol (one adapter each today, more interface to fix); a `Limits` value object (one more name for three numbers); deciding the post-Denial skip from `check` (it returns only the first limit reached, so a reached time or token limit would be hidden by the turn limit); a progress Run rebuilt so the turn limit cannot trip (hides the rule in the loop).
- **Callers**: the loop; later the framework steps, which keep the limits.

### iris/harness/loop

- **Interface**: `AgentLoop(provider, registry, gate, system: str, *, controller: TurnController | None = None, on_turn: Callable[[Turn], None] | None = None)`; `run(user_message) -> AgentRun`, never raising but `KeyboardInterrupt` and program bugs; each `run` has its own messages, so one loop serves several Runs. `on_turn` is called after each recorded Turn; an exception in it is logged and ignored.
- **Seam**: `run(user_message) -> AgentRun`, the course contract (CS9): the framework steps are its second adapter. Provider, gate `ask` and clock are passed in.
- **Rejected**: an event stream with observers and a replaceable message builder (six event types and three protocols to fix now, with one adapter each); `AgentLoop.from_settings` (ties the loop to settings and the Mock store; sub-agents need other identities and tools); test doubles as a public `iris.testing` module.
- **Callers**: `agent_hello`, `demo_ciclo`; later memory, context compaction, sub-agents, the evaluation suite.

### iris/harness/tool_turn (shared step)

- **Interface**: `handle_calls(calls, finish_reason, registry, gate) -> tuple[Outcome, ...]`, one per call, in order; never raises but `KeyboardInterrupt`. `Outcome(call, result)` with `status`, `message`, `line`. `run_turn` unchanged in signature and behaviour.
- **Seam**: none; one function with two callers.
- **Rejected**: the step inside the loop module (the single Turn would import the loop).
- **Callers**: `run_turn`, the loop.

## Risks / Trade-offs

- [The course's contract tests build `AgentLoop` or `TurnController` with other constructors] → constructors are free in the course; the tests are run after verify (open point 14 of the slice) and differences are reported, not copied.
- [A Run grows its messages without bound until a limit stops it] → the turn limit is always on; compaction is a later step.
- [A scripted test cannot show a real model degenerating] → the reproducible cases (same call repeated, two tools alternated) are tests; the live case waits for credentials (`iris-aex.1.26`).
- [`on_turn` errors are swallowed] → logged, so a broken line printer is visible with `--verbose`.
- [Claude receives its full tool list on every request of the loop, and a rebuilt minimal list on the final request after a Denial] → the existing Provider behaviour, covered by its tests; the Live runs check it with a real model.
