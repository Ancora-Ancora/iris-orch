# 03-agent-loop Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A hand-written agent loop for IRIS: Runs of Turns that always stop for one Stop reason, with limits, Approval inside the loop, an honest final answer and a trace.

**Architecture:** Plain-data Run record (`iris/schemas/run.py`), a pure `TurnController` owning limits and the clock, an `AgentLoop` that accumulates messages and delegates each Turn's calls to the shared step `handle_calls` in `iris/harness/tool_turn.py` (the only caller of `registry.execute`). Two commands on top: `agent_hello`, `demo_ciclo`.

**Tech Stack:** Python 3.13, dataclasses, pytest. No new dependency.

**Spec:** `openspec/changes/03-agent-loop/proposal.md`, `openspec/changes/03-agent-loop/specs/` (agent-loop, configuration, cli, identity), `openspec/changes/03-agent-loop/design.md` (binding: Decisions and Module design). Domain: orchestrator `GLOSSARY.md` (Run, Turn, Stop reason, Approval, Denial), ADR-0006, ADR-0007.

## Global Constraints

- Worktree for every task: `/home/pc/source/repos/iris/.worktrees/03-agent-loop/app` (branch `change/03-agent-loop`). Python: `.venv/bin/python` there (uv Python 3.13). Never run `-m live`.
- Tests: `.venv/bin/python -m pytest -q` must stay green (719 before this change). Tests never hit the network.
- Fixed course signatures (never change): `AgentLoop.run(user_message: str) -> AgentRun`; `TurnController.should_continue(run: AgentRun) -> bool`; `StopReason` members `COMPLETED | MAX_TURNS | MAX_TIME | MAX_COST | ERROR | DENIED`; `Turn(index, proposed_calls, results, message)`; `AgentRun(run_id, turns, final_message, stop_reason, usage, started_at, ended_at)`; and every existing contract listed in `CLAUDE.md` (registry, gate, `LLMProvider.complete`, `run_turn` behaviour).
- ADR-0007 extra fields, last and with defaults: `Turn.usage = Usage(0, 0)`, `Turn.finish_reason = "stop"`, `AgentRun.stop_detail = None`.
- `StopReason` values (printed words): `completed`, `max_turns`, `max_time`, `max_cost`, `error`, `denied`.
- Exact texts:
  - limit first line: `I stopped before finishing: the limit of {n} turns was reached.` / `... of {n} seconds ...` / `... of {n} tokens ...`
  - provider failure: `I stopped before finishing: the model could not be reached.`
  - incomplete answer: `I stopped before finishing: the model's answer was incomplete (finish reason {reason}).`
  - denial fallback: `The action was not performed: it was not approved.`
  - then `What happened:` and one `Outcome.line` per call of the Run, or `No action was taken.`
  - completed without visible text: `The model gave no answer text. What happened:` + lines (today's `run_turn` text)
  - stop details: `limit of {n} turns|seconds|tokens`; error: `one_line(str(error))`; incomplete: `the model's answer was incomplete (finish reason {reason})`.
- No condition in the loop on the request's content (R2, AC7). No agent framework. English for code, comments, docs and commit messages.
- Commit message per task: `<bd-id> 03-agent-loop: <summary>` (given per task). The implementer commits; never push.

## Review Focus

1. A critical call proposed at any Turn of the loop must go through the gate: no path in the loop calls the registry directly (test: source scan names only `handle_calls`).
2. The final answer must never claim success after a limit, a provider failure, an incomplete answer or a Denial (R7): every such path uses the program-written text with the outcome lines.
3. Denial at the last allowed turn and past the time/token limit: the final request is sent in the first case and skipped in the second (tests in Task 8).
4. Blank or refused-character answers (`is_blank`) at completion and after a Denial get the program text, not an empty answer.
5. `ProviderError` at the very first request: the Run has 0 Turns, stops as `error`, `What happened:` then `No action was taken.`; `agent_hello` exits 1 and still prints effects (`[no effects]`).

---

### Task 1: [iris-aex.6.1] Run record (`iris/schemas/run.py`)

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.1 03-agent-loop: Run record with StopReason, Turn and AgentRun`

**Files:** Create `iris/schemas/run.py`, `tests/test_run.py`.

**Interfaces — Produces:**
- `class StopReason(StrEnum)` with the six members and lowercase values above.
- `@dataclass(frozen=True) class Turn: index: int; proposed_calls: list[ToolCall]; results: list[ToolResult]; message: str | None; usage: Usage = Usage(0, 0); finish_reason: str = "stop"`
- `@dataclass(frozen=True) class AgentRun: run_id: str; turns: list[Turn]; final_message: str | None; stop_reason: StopReason | None; usage: Usage; started_at: datetime; ended_at: datetime | None; stop_detail: str | None = None` (the three optionals are `None` only while a Run is in progress).
- `run_as_dict(run: AgentRun) -> dict`: JSON-ready; datetimes `isoformat()`, `stop_reason` its value (or `None`), usage `{"input_tokens", "output_tokens"}`, each turn with `index`, `proposed_calls` (`id`, `name`, `arguments` raw string), `results` (`call_id`… use `ToolResult`'s own field names), `message`, `usage`, `finish_reason`; `run_id`, `final_message`, `stop_detail`.

- [ ] Step 1: tests — field order of `Turn` and `AgentRun` equals the course order followed by the ADR-0007 field (`[f.name for f in fields(Turn)]`); defaults; frozen (`FrozenInstanceError`); `[s.value for s in StopReason] == ["completed","max_turns","max_time","max_cost","error","denied"]`; `json.dumps(run_as_dict(run))` works and holds `"started_at": "2026-12-18T10:00:00+01:00"` and `"stop_reason": "max_turns"`.
- [ ] Step 2: run `.venv/bin/python -m pytest tests/test_run.py -q` → FAIL (module missing).
- [ ] Step 3: implement.
- [ ] Step 4: run the file, then the whole suite → PASS.
- [ ] Step 5: commit.

### Task 2: [iris-aex.6.2] Shared step `handle_calls` in `iris/harness/tool_turn.py`

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.2 03-agent-loop: shared step handle_calls, the only caller of execute`

**Files:** Modify `iris/harness/tool_turn.py`, `tests/test_tool_turn.py`.

**Interfaces — Produces:**
- `handle_calls(calls: Sequence[ToolCall], finish_reason: str, registry: ToolRegistry, gate: ApprovalGate) -> tuple[Outcome, ...]`: today's `_handle` order per call (incomplete finish reason, position > `MAX_CALLS`, `registry.check`, gate with exceptions → denied, `execute`, DENIED-text collision), one outcome per call in order, the INFO log line `call i/n: <name> <status>` per call (logger `iris.harness.tool_turn`, same text as today). Never raises but `KeyboardInterrupt`.
- `Outcome.message -> dict[str, str]` (today's `_tool_message` text) and `Outcome.line -> str` (`f"{one_line(name)}: {status}"`).
- `offered(registry) -> list[dict]` public (today's `_offered`), used by the loop.
- `run_turn` signature and behaviour unchanged, rebuilt on `handle_calls` and `Outcome.message`/`line`.

- [ ] Step 1: tests — `handle_calls` returns one outcome per call in order with a denied first call and a done second; `Outcome.message` for done/denied/failed equals today's texts; `Outcome.line == "send_message: denied"`; change `test_only_the_turn_executes_tools` so the only function containing `.execute(` is `handle_calls`.
- [ ] Step 2: run → the new tests FAIL.
- [ ] Step 3: refactor.
- [ ] Step 4: whole suite PASS, with every existing test in `tests/test_tool_turn.py` and `tests/test_tools_hello.py` unchanged apart from the scan test.
- [ ] Step 5: commit.

### Task 3: [iris-aex.6.3] Scripted model and fake clock (`iris/harness/scripted.py`)

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.3 03-agent-loop: scripted provider and fake clock for the demo and tests`

**Files:** Create `iris/harness/scripted.py`, `tests/test_scripted.py`.

**Interfaces — Produces:**
- `ScriptedProvider(steps: Sequence[LLMResponse | ProviderError])` subclass of `LLMProvider`: each `complete` records `(copy of messages, tools)` in `.requests` and plays the next step (raises it when it is a `ProviderError`); past the end it repeats the last step. Module docstring: for `demo_ciclo` and tests, not used by the rest of the package.
- helpers `answer(text, usage=Usage(10, 5)) -> LLMResponse` (finish `stop`) and `calls(*pairs: tuple[str, dict], usage=Usage(10, 5), finish_reason="tool_calls") -> LLMResponse` with ids `call_<n>` from a module counter, unique per process.
- `FakeClock(start: datetime, step: timedelta = timedelta(0))`: `__call__()` returns the current time then advances it by `step`; `advance(seconds: float)`.

- [ ] Step 1: tests for playing, repeating the last step, raising, recording; clock readings with step and `advance`.
- [ ] Step 2: FAIL. Step 3: implement. Step 4: PASS + suite. Step 5: commit.

### Task 4: [iris-aex.6.8] Limit settings (`iris/config.py`)

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.8 03-agent-loop: limits of a run in the settings`

**Files:** Modify `iris/config.py`, `tests/test_config.py`, `.env.example`, `README.md`, `CLAUDE.md` (configuration paragraph).

**Interfaces — Produces:** `Settings` gains, last and with defaults, `max_turns: int = 8`, `max_seconds: int | None = None`, `max_tokens: int | None = None`; `load_settings` reads cli keys `max_turns`, `max_seconds`, `max_tokens` and `IRIS_MAX_TURNS`, `IRIS_MAX_SECONDS`, `IRIS_MAX_TOKENS` through the existing `pick`; a value that is not `str.isdecimal()` with int > 0 raises `ConfigError(f"{NAME} must be a whole number greater than 0")` (NAME = the variable name, also when given on the command line).

- [ ] Step 1: tests for the three spec scenarios (defaults; env over `.env`: `IRIS_MAX_TURNS=3`, `IRIS_MAX_SECONDS=30` in env and `IRIS_MAX_TURNS=5` in `.env` → 3 and 30; `0`, `-5`, `molti` for `IRIS_MAX_TOKENS` → error naming it) and command line over env.
- [ ] Step 2: FAIL. Step 3: implement + docs. Step 4: PASS + suite. Step 5: commit.
Covers: configuration / Limits of a run (all three scenarios).

### Task 5: [iris-aex.6.9] `SOUL.md` for tasks of several steps

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.9 03-agent-loop: SOUL.md asks for one step at a time and no repeated failures`

**Files:** Modify `SOUL.md`, `tests/test_identity_files.py`.

Add to `## Boundaries` exactly:
- `When a request needs several steps, take them one at a time and use what each result says.`
- `If a tool keeps failing or a search finds nothing, do not repeat it more than once: say what you could not do.`

- [ ] Step 1: test `test_soul_for_tasks_of_several_steps` asserting both sentences are in the Boundaries section. Step 2: FAIL. Step 3: edit. Step 4: PASS + suite (existing identity tests unchanged). Step 5: commit.
Covers: identity / Personal-mode identity (three scenarios).

### Task 6: [iris-aex.6.4] `TurnController` (`iris/harness/turn_controller.py`)

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.4 03-agent-loop: turn controller with turn, time and token limits`

**Interfaces — Consumes:** Task 1 (`AgentRun`, `StopReason`), Task 3 (`FakeClock` in tests), `iris.harness.now.local_now`.
**Produces:**
- `class Stop(NamedTuple): reason: StopReason; detail: str`
- `TurnController(max_turns: int = 8, max_seconds: int | None = None, max_tokens: int | None = None, clock: Callable[[], datetime] = local_now)`; `ValueError` when a given limit < 1; attribute `clock`.
- `check(run: AgentRun) -> Stop | None`: in this order — `len(run.turns) >= max_turns` → `Stop(MAX_TURNS, f"limit of {max_turns} turns")`; `max_seconds` set and `(clock() - run.started_at).total_seconds() >= max_seconds` → `MAX_TIME`, `limit of N seconds`; `max_tokens` set and `input + output tokens of run.usage >= max_tokens` → `MAX_COST`, `limit of N tokens`; else `None`. Reads the clock once per call at most (only when `max_seconds` is set).
- `should_continue(run) -> bool` is `self.check(run) is None`.
- `limit_sentence(stop: Stop) -> str` helper (module function): `I stopped before finishing: the {detail} was reached.`

- [ ] Steps: tests (each limit alone, defaults off, order when two are reached, `should_continue`, `ValueError`), FAIL, implement, PASS + suite, commit.

### Task 7: [iris-aex.6.5] `AgentLoop` core (`iris/harness/loop.py`)

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.5 03-agent-loop: agent loop with turns, limits and trace`

**Interfaces — Consumes:** Task 1, Task 2 (`handle_calls`, `offered`, `Outcome`), Task 3, Task 6.
**Produces:** `AgentLoop(provider: LLMProvider, registry: ToolRegistry, gate: ApprovalGate, system: str, *, controller: TurnController | None = None, on_turn: Callable[[Turn], None] | None = None)`; `run(user_message: str) -> AgentRun`.

Algorithm (this task: completed Runs and limit stops; Task 8 adds Denial, errors and incomplete answers):
1. `run_id = str(uuid.uuid4())`; `started_at = controller.clock()`; messages `[{"role":"system","content":system},{"role":"user","content":user_message}]` (new list per Run).
2. Loop: build the in-progress `AgentRun` (optionals `None`, usage = sum of turns); `stop = controller.check(progress)`; if stop → finish with `stop.reason`, `stop.detail`, final answer `limit_sentence(stop)` + `\nWhat happened:` + lines of all outcomes of the Run (or `No action was taken.`).
3. `response = provider.complete(messages, offered(registry))`; outcomes = `handle_calls(response.tool_calls, response.finish_reason, registry, gate)` (empty when no calls); record `Turn(index, list(response.tool_calls), [o.result for o in outcomes], response.content or None, response.usage, response.finish_reason)`; call `on_turn` (exceptions except `KeyboardInterrupt` logged with `logging.getLogger(__name__).exception` and ignored).
4. No calls and finish `stop` → COMPLETED; final = `response.content` unless `is_blank` → `The model gave no answer text. What happened:` + lines (or `No action was taken.`).
5. With calls: append `{"role":"assistant","content":response.content,"tool_calls":list(response.tool_calls)}` and each `o.message`; next Turn.
6. Finish: `ended_at = controller.clock()`, usage = sum of Turns' usage.

- [ ] Step 1: tests in `tests/test_loop.py` with `ScriptedProvider`, a real `build_registry(Store())`, `ApprovalGate(registry, ask)` with a simulated `ask`, `FakeClock`: one test per Covers line below (two-step task search→note→answer with 3 Turns and COMPLETED; third request holds identity, request, both assistant messages with calls and both outcomes in order; answer at once = 1 Turn; message proposed at Turn 2 and denied → not sent and outcome DENIED (stop reason asserted in Task 8, here only that nothing was sent); failing tool → error in next request and Run goes on; truncated answer with calls → none runs, outcomes say incomplete, Run goes on; max_turns=3 always-search → 3 Turns, 3 searches, MAX_TURNS; max_turns=1 search → search ran, 1 request, MAX_TURNS; 60 s limit with clock 61 s past before request 2 → MAX_TIME with 1 Turn; 1000 tokens with first answer 900+200 → MAX_COST with 1 Turn; no time/token limits, answer at Turn 5 after 1 000 000 tokens and 3 simulated hours → COMPLETED; trace fields per Turn and summed usage; two Runs → different run_id and duration = ended - started; clock fixed at 2026-12-18 10:00:00+01:00 → both times that instant).
- [ ] Step 2: FAIL. Step 3: implement. Step 4: PASS + suite. Step 5: commit.
Covers: agent-loop / The loop pursues a request (3), Calls of a turn / Critical call proposed inside the loop (AC5), Failing tool inside the loop, Truncated answer with calls; Limits of a run (5); Trace of a run (3).

### Task 8: [iris-aex.6.6] Denial, errors and program-written answers in the loop

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.6 03-agent-loop: denial, provider errors and incomplete answers end the run honestly`

**Interfaces — Consumes:** Task 7.
Behaviour (exact texts in Global Constraints):
- A Turn with at least one outcome `denied`: append its assistant and tool messages as usual; then, unless `controller.check(progress)` is `MAX_TIME` or `MAX_COST`, send `provider.complete(messages, None)`, record it as a Turn (no calls, its usage and finish reason); final = its text, or on `ProviderError` / blank text: `The action was not performed: it was not approved.` + `\nWhat happened:` + lines; stop `DENIED`, `stop_detail None`. When skipped: same fixed text, stop `DENIED`.
- `ProviderError` at any request (not the post-denial one) → stop `ERROR`, `stop_detail = one_line(str(error))`, final = provider-failure sentence + `What happened:` + lines; Turns done so far kept. Only `ProviderError` is caught.
- No calls and finish `length` / `content_filter` / `other` → record the Turn, stop `ERROR`, detail `the model's answer was incomplete (finish reason X)`, final = incomplete sentence, then `visible_only(content)` when not blank, then `What happened:` + lines.

- [ ] Step 1: tests — calls after a denied one (message denied, note, second message approved → note saved, 2nd sent, 1st not); every Stop reason reachable (six scripted Runs); denied message then "Non l'ho inviato" → last request had `tools is None`, final is that text, DENIED; max_turns=1 + denial → one more request without tools, DENIED; denial then `ProviderError` → DENIED with the fixed text; max_turns=2 always-search → final starts with `I stopped before finishing`, names `limit of 2 turns`, lists `search_web: done` twice; blank answer → program list; note, search, then `ProviderError` → ERROR, 2 Turns, note saved, detail holds the failure, both listed done; `length` without calls → ERROR, detail names `length`, final has the incomplete sentence then the partial text; denial with clock past the time limit → no extra request, DENIED fixed text.
- [ ] Steps 2–5 as usual.
Covers: Calls of a turn / Calls after a denied one; Stop reasons; Denial inside the loop (3); Final answer written by the program (2); Unrecoverable errors (2).

### Task 9: [iris-aex.6.7] The loop decides nothing on content; degenerating models stop

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.7 03-agent-loop: tests for content-free decisions and degenerating loops`

**Files:** Create `tests/test_loop_degenerate.py` (tests only, no production change expected; if one is needed, stop and report).
- [ ] Tests: same request with two scripted models proposing different tools → each Run ran exactly its model's tools; a model repeating the same `search_web` call forever and one alternating `search_web` / `recall`, both with `max_turns=4` → MAX_TURNS, 4 Turns, final starts with `I stopped before finishing` and lists each call done; plus a source check that `iris/harness/loop.py` never reads `user_message` except to put it in the first user message (AST: `user_message` used exactly once).
- [ ] Run, PASS + suite, commit.
Covers: The model proposes, the loop decides / Same request, different proposals (AC7); Limits of a run / The loop always stops (AC2).

### Task 10: [iris-aex.6.10] `agent_hello` command

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.10 03-agent-loop: agent_hello command`

**Interfaces — Consumes:** Tasks 1, 4, 6, 7, 8; `tools_hello` building blocks.
**Files:** Create `iris/agent_hello.py`, `tests/test_agent_hello.py`, `iris/effects.py` (moved `effect_lines(before, after)` and `print_effects(before, after)` from `tools_hello`, same text; `tools_hello` imports them); update `README.md`, `CLAUDE.md` commands block.

Behaviour: argparse `prog="iris.agent_hello"`, options `--verbose`, `--model`, `--identity`, `--nega`, `--max-turns`, `--max-seconds`, `--max-tokens` (strings, passed to `load_settings` as cli keys), `--trace`, `request` nargs `+`. Build settings, provider, identity, `Store`, registry, gate, system `f"{identity}\n\n{date_line(now)}"` (`_now()` monkeypatchable like `tools_hello`), `TurnController` from settings, `on_turn` printing `turn N: <line>, <line>` or `turn N: answer` to stderr. Config/identity/`ValueError` errors → `iris: <one line>` exit 1 before any request. After the Run (effects printed in a `finally`): stderr `stop: <value>` or `stop: <value> (<detail>)`; with `--verbose` first `[provider=... model=... identity=...]` before the Run and `[run_id=...]` after; with `--trace` `json.dumps(run_as_dict(run), ensure_ascii=False, indent=2)` on stderr; stdout `visible_only(final_message)`; exit 1 for `error`, else 0. `--verbose` also attaches the `iris.harness.tool_turn` INFO handler as `tools_hello` does.

- [ ] Tests (monkeypatch `create_provider` to a `ScriptedProvider`, `ask_on_terminal` not reached with `--nega`): one per cli Covers line, plus provider failure at the first request → `[no effects]`, `stop: error (...)`, exit 1; `tools_hello` tests still pass.
- [ ] Steps as usual.
Covers: Pursue a request / Task completed; Progress of a run / Lines of a run; Exit code of a run (3); Options of the run command (3).

### Task 11: [iris-aex.6.11] `demo_ciclo`

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.11 03-agent-loop: loop demo without a key`

**Files:** Create `iris/demo_ciclo.py`, `tests/test_demo_ciclo.py`; README and CLAUDE.md commands block.
Scenarios (argument choices `limite`, `diniego`, `errore`, `tempo`, `costo`, `chiedi`; none = default), each with `ScriptedProvider`, `build_registry(Store())`, printing for every request `request N: tools offered: <names|none>` and the roles, `turn N: ...` lines, then `stop: <value>` and `answer: <final>`, then the messages sent count `messages sent: N`:
- default: search `{"query": "risotto recipe"}`, then `save_note` with a summary, then an answer → 3 Turns, completed.
- `limite`: always search, `max_turns=3` → max_turns.
- `diniego`: `send_message` to Marta Rossi, simulated `n` shown as `question: ... -> n`, then an answer → denied.
- `errore`: `save_note`, then `ProviderError("simulated failure: the model is unreachable")` → error.
- `tempo`: `max_seconds=60`, `FakeClock(step=45 s)` → max_time.
- `costo`: `max_tokens=1000`, every answer `Usage(500, 100)` → max_cost.
- `chiedi`: `send_message` with `ask_on_terminal` → `s` completed with 1 sent; otherwise denied with 0.
Exit code 0 for every scenario (it is a demo), 2 for an unknown argument.
- [ ] Tests for the three Covers scenarios (for `chiedi`, monkeypatch the terminal as `tests/test_demo_strumenti.py` does). Steps as usual.
Covers: Loop demo without a key (3).

### Task 12: [iris-aex.6.12] Live runs of the loop

Worktree: `.worktrees/03-agent-loop/app`. Commit: `iris-aex.6.12 03-agent-loop: live runs of the loop`

**Files:** Modify or add under `tests/live/` following `tests/live/test_live.py` and `credentials.py` (skip per Provider without credentials): a two-step task ("Cerca una ricetta del risotto e salvane un riassunto come nota") asserting a COMPLETED or honest stop with at least one `search_web` and one `save_note` outcome, recording the trace; a denied message with `deny_all` asserting no message sent and stop `denied`. Add the run-recording instructions to `docs/live-runs.md` (a section for the loop, no rows: they are not run now).
- [ ] Verify: `.venv/bin/python -m pytest -q` deselects them; `.venv/bin/python -m pytest -m live --collect-only -q` lists them for both Providers. Do NOT run them. Commit.
Covers: Live runs of the loop / Live loop runs stay out of the tests.
