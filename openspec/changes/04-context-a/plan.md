# 04-context-a Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One module builds the Context of every request of a Run, keeps it within a budget and measures it; oversized Tool results go to an Archive the model reads in portions.

**Architecture:** Plain data in `iris/schemas/context.py`, one token estimate in `iris/harness/tokens.py`, an in-memory `ContextArchive`, and a `ContextManager` that rebuilds the Context from `AgentRun.turns` at each request. `AgentLoop` stops keeping messages and takes the manager instead of the system text. `read_archive` is the sixth Tool, in `agent_hello` only.

**Tech Stack:** Python 3.13, dataclasses, pytest. No new dependency.

**Spec:** `openspec/changes/04-context-a/proposal.md`, `openspec/changes/04-context-a/specs/` (context, agent-loop, tools, configuration, cli), `openspec/changes/04-context-a/design.md` (binding: Decisions and Module design). Domain: orchestrator `GLOSSARY.md` (Context, Context budget, Archive, Excerpt, Run, Turn), ADR-0006, ADR-0007.

## Global Constraints

- Worktree for every task: `/home/pc/source/repos/iris/.worktrees/04-context-a/app` (branch `change/04-context-a`). Python: `.venv/bin/python` there. Never run `-m live`. Never open anything under `materiali/`.
- `.venv/bin/python -m pytest -q` stays green (846 passed, 16 deselected before this change; about 7 s). Tests never hit the network.
- Fixed course signatures: `ContextManager.build(run: AgentRun, extra: list = None) -> list[Message]`; `ContextArchive.save(content: str, kind: str) -> str`; `ContextArchive.read(ref: str, offset: int = 0, limit: int = 200) -> str`; `Message` fields `role, content, tool_call_id, pinned, tool_calls`; `ContextPolicy` fields `max_tokens, compact_threshold, always_include, keep_recent, max_tool_result_tokens`; `ContextBudgetExceeded`. Every contract already listed in `CLAUDE.md` keeps its signature; `AgentRun`, `Turn` and `Usage` get no field.
- No `compact`, `should_compact`, `restart` or `Handoff`, not even as stubs: they belong to `04-context-b`.
- Estimate: `ceil(UTF-8 bytes / 3)`, encoding with `surrogatepass`. Message: 4 + content; call: 4 + id, name, arguments; tool message: also its call id; Tool declaration: `estimate(json.dumps(declaration, ensure_ascii=False))`.
- Values: budget 100000, result threshold 2000 (minimum 500), Excerpt 200 tokens, archived lines 200 characters, at most 5 extra items.
- Exact texts:
  - Excerpt first line: `[archived result {ref}: {n} lines, about {t} tokens; the first {k} lines follow. Read on with read_archive(ref="{ref}", offset={k})]`; when lines were split, a second line `[Lines longer than 200 characters were split.]`
  - cut read, last line: `[cut: lines {a}-{b} of {n}, counting from 0; read on with offset={b+1}]`
  - budget error: `context budget of {budget} tokens exceeded: about {needed} needed`
  - final answer over budget: `I stopped before finishing: the context does not fit its budget.` then today's `What happened:` block
  - log line per request, info level, logger `iris.harness.context_manager`: `context {n}: about {t} tokens, {r} reused`
- English for code, comments, docs and commit messages. The implementer commits with the message given per task, and never pushes.

## Review Focus

1. A whole oversized result must not reach the provider by any path, the final request after a Denial included (test in Task 7).
2. Archived text with `\r\n`, blank lines or a final newline reads back exactly; only `\n` separates lines (test in Task 2).
3. The model writes `offset` as `3.0`, which JSON Schema accepts as an integer: the read works instead of failing on a float index (test in Task 4).
4. One manager serving two Runs: references of the first stay readable, its messages do not leak into the second, and the measures start again (test in Task 6).
5. A text with an unpaired surrogate in the person's request never crashes the estimate (test in Task 1); sending it stays as today, outside this change.

---

### Task 1: [iris-aex.7.1] Token estimate and Context records

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.1 04-context-a: token estimate, Message, ContextPolicy and ContextBudgetExceeded`

**Files:** Create `iris/harness/tokens.py`, `iris/schemas/context.py`, `tests/test_tokens.py`, `tests/test_context_schemas.py`.

**Interfaces — Produces:**
- `iris/harness/tokens.py`: `estimate(text: str) -> int`; `message_tokens(message: Message) -> int`; `tools_tokens(tools: Sequence[dict]) -> int`.
- `iris/schemas/context.py`: `@dataclass(frozen=True) Message(role: str, content: str, tool_call_id: str | None = None, pinned: bool = False, tool_calls: list[ToolCall] = [])` (default factory); `as_provider_dict(message) -> dict`; `@dataclass(frozen=True) ContextPolicy(max_tokens: int = 100_000, compact_threshold: float = 0.8, always_include: tuple[str, ...] = (), keep_recent: int = 6, max_tool_result_tokens: int = 2_000)`, validated in `__post_init__`; `MIN_TOOL_RESULT_TOKENS = 500`; `ContextBudgetExceeded(Exception)` built as `(needed: int, budget: int)` with those attributes; `RequestMeasure(tokens: int, reused: int)` and `ContextMeasures(requests: tuple[RequestMeasure, ...] = ())`, frozen, with properties `peak` and `total` (0 when empty); `measures_as_dict(measures) -> dict`: `{"requests": [{"tokens", "reused"}], "peak", "total"}`.

- [ ] Step 1: tests:
  - `estimate("a" * 300) == 100`, `estimate("€" * 100) == 100`, `estimate("") == 0`, `estimate("ab") == 1`, `estimate("\udcff") == 1`.
  - Message, call, tool message and declaration costs follow the Global Constraints, checked with explicit numbers.
  - Field order of `Message` and `ContextPolicy` equals the course order; policy defaults; both frozen.
  - `as_provider_dict` gives exactly `{"role", "content"}` for system and user, adds `tool_call_id` only for role `tool`, adds `tool_calls` only when there are some, never `pinned`.
  - `ContextPolicy` raises `ValueError` for `max_tokens=0`, `compact_threshold` `-0.1` and `1.1`, `keep_recent=-1`, `max_tool_result_tokens=499`; 500 is accepted.
  - `str(ContextBudgetExceeded(1234, 1000)) == "context budget of 1000 tokens exceeded: about 1234 needed"`.
  - Measures of `(10, 0)` and `(25, 10)`: peak 25, total 35, and the dictionary form is JSON-ready.
- [ ] Step 2: run both files, expect FAIL (modules missing).
- [ ] Step 3: implement. The `compact_threshold` and `keep_recent` docstring says they are used from compaction on.
- [ ] Step 4: both files, then the whole suite, PASS.
- [ ] Step 5: commit.

### Task 2: [iris-aex.7.2] ContextArchive

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.2 04-context-a: ContextArchive with bounded reads`

**Files:** Create `iris/harness/context_archive.py`, `tests/test_context_archive.py`.

**Interfaces — Consumes:** `estimate` (Task 1). **Produces:** `ContextArchive(max_read_tokens: int = 2_000)`; `save`, `read` (fixed signatures); `size(ref: str) -> tuple[int, int, bool]` = lines, estimated tokens of the original text, whether lines were split; `MAX_LINE = 200`.

- [ ] Step 1: tests:
  - First two saves give `arc-1` and `arc-2`; kinds `tool_result` and `compacted` accepted, another raises `ValueError`.
  - 400 lines `line 0`..`line 399`: `read(ref, 35, 5)` equals `"\n".join` of the originals 35-39, nothing added; a portion that ends with the text (`read(ref, 390, 200)`) has no note either.
  - `"a\r\n\n  b\n"` reads back identical.
  - A single line of 20 000 characters: reading from 0 and following each note's offset until no note, the pieces joined without line breaks and notes equal the original; `size` says 100 lines and `True`.
  - 400 lines of 90 characters (30 tokens each), cap 2000, `read(ref, 0, 400)`: `estimate(result) <= 2000`, last line matches the cut text with the right `a`, `b`, `n`; following the offsets to the end gives all 400 lines, none lost or repeated.
  - Cap 500 with lines of 200 characters of 4 bytes: every read still holds at least one whole line and stays within 500.
  - Unknown reference: `KeyError`. `offset=400` on 400 lines: `ValueError` whose text holds `400 lines`. `offset=-1`, `limit=0`: `ValueError`.
- [ ] Step 2: run, FAIL. Step 3: implement (split on `"\n"` only, then pieces of `MAX_LINE`; when the portion exceeds the cap, keep the most whole lines that fit together with the note). Step 4: file, then suite, PASS. Step 5: commit.

### Task 3: [iris-aex.7.3] Results that can always be sent

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.3 04-context-a: replace unsendable characters in tool results`

**Files:** Modify `iris/tools/registry.py` (`execute`), `tests/test_registry.py`, `tests/test_tool_turn.py`.

- [ ] Step 1: tests: a Tool returning `"caf\udcff \u202e ok\n"` gives content `"caf\ufffd \u202e ok\n"` and `error is None`; a text without surrogates is returned unchanged; in `run_turn` the second request's messages encode with `json.dumps(..., ensure_ascii=False, default=str).encode("utf-8")`; a Tool raising `ValueError("bad \udcff")` gives an error that encodes too (already true: keep it pinned).
- [ ] Step 2: run the new tests, the first and third FAIL. Step 3: replace each `U+D800`-`U+DFFF` with `U+FFFD` on a successful output, in `execute` only. Step 4: files, then suite, PASS. Step 5: commit.

### Task 4: [iris-aex.7.4] `read_archive`

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.4 04-context-a: read_archive tool, registered when an archive is given`

**Files:** Create `iris/tools/read_archive.py`, `tests/test_read_archive.py`. Modify `iris/tools/__init__.py`.

**Interfaces — Consumes:** `ContextArchive` (Task 2). **Produces:** `read_archive.SPEC`, `read_archive.make(archive: ContextArchive) -> Callable[..., str]`; `build_registry(store: Store, archive: ContextArchive | None = None) -> ToolRegistry`, the sixth Tool last.

- [ ] Step 1: tests, all through `registry.execute`: names with an archive are the five plus `read_archive` last, without it the five of today; risk `READ_ONLY` and `ApprovalGate.requires_approval` false; reading `{"ref", "offset": 35, "limit": 5}` gives the lines, defaults are 0 and 200; `"offset": 3.0` works; unknown reference gives the error `unknown archive reference arc-9`; offset past the end gives an error with the number of lines; `offset: -1`, `limit: 0`, a missing `ref` and an unknown field are refused by the schema.
- [ ] Step 2: FAIL. Step 3: implement, schema as design.md says, `additionalProperties: false`; the description tells the model when to use it (an archived result shown only in part), that lines count from 0, and to read only the portion it needs. Step 4: file, `tests/test_tools.py` unchanged, suite, PASS. Step 5: commit.

### Task 5: [iris-aex.7.5] ContextManager: build, budget, measures

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.5 04-context-a: ContextManager builds, bounds and measures the context`

**Files:** Create `iris/harness/context_manager.py`, `tests/test_context_manager.py`.

**Interfaces — Consumes:** Task 1; `ContextArchive` (Task 2); `Outcome(call, result).message["content"]` (`iris/harness/tool_turn.py`) for the text of an outcome; `date_line` (`iris/harness/now.py`). **Produces:** `ContextManager(system: str, policy: ContextPolicy = ContextPolicy(), archive: ContextArchive | None = None)`, `.start(request: str, *, at: datetime) -> None`, `.offer(tools: list[dict] | None) -> None`, `.build(run: AgentRun, extra: list | None = None) -> list[Message]`, property `.measures -> ContextMeasures`; `MAX_EXTRA = 5`.

- [ ] Step 1: tests on hand-made `AgentRun`s:
  - Two Turns with calls: roles `system, user, assistant, tool, assistant, tool`; calls, call ids and outcome texts (`DENIED: ...`, `ERROR: ...` included) as the loop sends them today; building twice gives equal lists; a Turn's `message=None` gives content `""`.
  - Start at 2026-12-18T10:00:00+01:00 (a Friday): user content is `Current date and time: Friday 2026-12-18T10:00:00+01:00\n\n<request>`; the identity is unchanged, `pinned`, and first; `always_include` texts follow it as pinned system messages.
  - 7 extra items (`Message("user", ...)`): the first 5, in order, just before the person's message. Budget with room for one of 3: only the first. An item with another role: `ValueError`.
  - A budget equal to the exact size passes; one token less raises `ContextBudgetExceeded` with both numbers; a Context that fits without Tools fails after `offer(tools)`; a failed build adds no measure.
  - Three builds of a growing Run with the same Tools: `reused` is 0, then the whole size of the request before; `peak` and `total` follow. `offer(None)` before the next build: `reused` 0. Two builds with an unchanged Run: the second reuses everything.
  - `build` before `start`: `RuntimeError`. One log line per built request, with the exact text.
- [ ] Step 2: FAIL. Step 3: implement; results are passed whole in this task. Step 4: file, then suite, PASS. Step 5: commit.

### Task 6: [iris-aex.7.6] Oversized results and their Excerpt

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.6 04-context-a: oversized results archived once, with an Excerpt in their place`

**Files:** Modify `iris/harness/context_manager.py`, `tests/test_context_manager.py`.

**Interfaces — Consumes:** `ContextArchive.save`, `.read`, `.size`.

- [ ] Step 1: tests, policy threshold 500 unless said:
  - A result of exactly 500 tokens enters whole; 501 is replaced. An oversized error or Denial text is never archived.
  - The Excerpt: exact first line; then the first lines, at most 200 estimated tokens and at least one; `k` in the header equals the number of lines shown, and `read(ref, k, 5)` gives the lines that follow; the split notice only when lines were split. The whole text is in no message. `run.turns[...]` still holds it whole.
  - Five builds over a growing Run: one `save`, the same reference, and the measured prefix still counts the Excerpt.
  - Two oversized results in one Turn, also with the same call id: two references.
  - An archive whose `save` raises: the result stays whole, one warning is logged, the next build tries again; with a small budget, `ContextBudgetExceeded`.
  - Two Runs on one manager (`start` twice, different `run_id`): the reference of the first stays readable, the second Context holds none of the first's messages, `measures` starts again.
- [ ] Step 2: FAIL. Step 3: implement; remember the Excerpt by `(run_id, turn.index, position)`; compare `estimate(result.content)` with the threshold strictly. Step 4: file, then suite, PASS. Step 5: commit.

### Task 7: [iris-aex.7.7] The loop on the manager

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.7 04-context-a: the agent loop delegates the context to the manager`

**Files:** Modify `iris/harness/loop.py`, `iris/agent_hello.py`, `iris/demo_ciclo.py`, `tests/test_loop.py`, `tests/test_loop_degenerate.py`, `tests/test_agent_hello.py`, and any other test that builds an `AgentLoop`.

**Interfaces — Consumes:** Tasks 1, 5, 6. **Produces:** `AgentLoop(provider, registry, gate, context: ContextManager, *, controller=None, on_turn=None)`; `run` unchanged.

- [ ] Step 1: in the tests' helpers build the loop with `ContextManager("You are IRIS.")`, and adapt only the assertions on the person's message, which now starts with the date line. New tests in `tests/test_loop.py`:
  - The person's message holds the date of the fake clock, equal to `run.started_at`, in every request.
  - Identity over budget: 0 requests, stop `error`, 0 Turns, detail `context budget of ... exceeded: about ... needed`, final answer the exact text with `No action was taken.`
  - A note saved, then the second request over budget: 1 Turn, the note stays, the answer lists `save_note: done`.
  - A denied message, then the final request over budget: 1 request sent, stop `denied`, the fixed answer.
  - A Tool returning 5 000 tokens, then four more Turns: no request holds the whole text, all show the same reference, the archive holds one copy, `run.turns[0].results[0].content` is whole.
  - The same with a message denied in the next Turn: the final request without Tools holds the Excerpt, not the text.
  - The same script and a 1 500-token result with thresholds 2 000 and 1 000: whole, then Excerpt.
  - Source check: `loop.py` builds no message dictionary (no `"role"` in its source).
- [ ] Step 2: FAIL. Step 3: implement with one private helper for both requests (offer, build, convert with `as_provider_dict`, complete); limits stay checked before it. `agent_hello` builds `ContextManager(identity)` and loses `_now`; `demo_ciclo` builds `ContextManager("You are IRIS.")`. Step 4: whole suite, `.venv/bin/python -m iris.demo_ciclo` and `... diniego` by hand, PASS. Step 5: commit.

### Task 8: [iris-aex.7.8] Context limits in the settings

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.8 04-context-a: context budget and result threshold in the settings`

**Files:** Modify `iris/config.py`, `.env.example`, `README.md`, `CLAUDE.md`, `tests/test_config.py`, `tests/conftest.py` (add the two variables, and the three `IRIS_MAX_*` of the Run, to `ENVIRONMENT_VARIABLES`).

**Interfaces — Produces:** `Settings.context_max_tokens: int = 100_000`, `Settings.max_tool_result_tokens: int = 2_000`, last fields.

- [ ] Step 1: tests: defaults; `IRIS_CONTEXT_MAX_TOKENS=8000` from the environment with `IRIS_MAX_TOOL_RESULT_TOKENS=1000` from `.env`; environment over `.env`; `0` and `molti` give `ConfigError("IRIS_CONTEXT_MAX_TOKENS must be a whole number greater than 0")`; `499` gives `ConfigError("IRIS_MAX_TOOL_RESULT_TOKENS must be at least 500")`, `molti` the whole-number text; 500 accepted.
- [ ] Step 2: FAIL. Step 3: implement, taking defaults and minimum from `iris/schemas/context.py`; document both, and how they differ from `IRIS_MAX_TOKENS` (one request against a whole Run). Step 4: file, then suite, PASS. Step 5: commit.

### Task 9: [iris-aex.7.9] `agent_hello`: policy, sixth Tool, measures

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.9 04-context-a: agent_hello applies the context policy and shows its measures`

**Files:** Modify `iris/agent_hello.py`, `tests/test_agent_hello.py`, `README.md`, `CLAUDE.md`.

**Interfaces — Consumes:** everything above.

- [ ] Step 1: tests: the first request offers six Tools, `read_archive` last, and nobody is asked when the model calls it; `IRIS_CONTEXT_MAX_TOKENS=10` gives 0 requests, `stop: error (context budget of 10 tokens exceeded: about ... needed)`, the program's answer on stdout and exit code 1; `--verbose` on three requests prints `[context 1: about ... tokens, 0 reused]` to `[context 3: ...]` and after the Run `[context: 3 requests, peak about ... tokens, total about ...]`; `--trace` gives one JSON object with today's fields unchanged plus `context`, equal to `measures_as_dict`; without options `context` appears nowhere on stderr; log handlers and levels are restored after the command. `tests/test_tools_hello.py` passes unchanged.
- [ ] Step 2: FAIL. Step 3: implement: one `ContextArchive(settings.max_tool_result_tokens)` shared by the registry and the manager; the context logger handled like the existing call logger. In `CLAUDE.md` add the new fixed contracts, our own names (`offer`, `start`, `measures`, `size`, `estimate`, `as_provider_dict`) and the rule that only the manager builds the Context of a Run; in `README.md` the sixth Tool and the measures. Step 4: file, then suite, PASS. Step 5: commit.

### Task 10: [iris-aex.7.10] `demo_contesto`

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.10 04-context-a: demo_contesto with archivio and budget`

**Files:** Create `iris/demo_contesto.py`, `tests/test_demo_contesto.py`. Modify `README.md`, `CLAUDE.md`.

- [ ] Step 1: tests: `archivio` exits 0 and prints the Excerpt's header with `arc-1`, 400 lines and the size, the `read_archive` call, its result with the detail of line 237, the estimated size of each request, `stop: completed` and an answer holding the detail; the whole report is never printed; `budget` exits 0 and prints `stop: error` with both numbers and `requests sent: 0`; no argument and an unknown one are usage errors (exit code 2).
- [ ] Step 2: FAIL. Step 3: implement in the style of `iris/demo_ciclo.py` with `ScriptedProvider`: a registry from `build_registry(Store(), archive)` plus a scripted read-only `read_report` (400 lines, the detail, for example an access code, at line 237 counting from 0), a script that reads lines 235-239 of `arc-1`; `budget`: an identity above a budget of 500. Step 4: file, suite, both scenarios by hand, PASS. Step 5: commit.

### Task 11: [iris-aex.7.11] Live run of the Archive

Worktree: `.worktrees/04-context-a/app`. Commit: `iris-aex.7.11 04-context-a: live run that finds a detail in an archived result`

**Files:** Create `tests/live/test_live_context.py`. Modify `tests/test_live_collection.py`, `docs/live-runs.md` (how to record it, no row).

- [ ] Step 1: in `tests/test_live_collection.py` expect `test_live_context.py::test_detail_in_archived_result[openai|anthropic]` with `-m live`, and the module absent by default. Step 2: FAIL.
- [ ] Step 3: write the live test: the real provider through `create_provider(load_settings(...))`, a registry with the Archive plus a read-only `read_report` whose detail sits in the middle, a request for that detail; it asserts that the Run completed, that a `read_archive` call is done, that the answer holds the detail, and prints each request's estimate beside the Turn's reported input tokens. Do NOT run it: there are no credentials, and Live runs are only on request. Step 4: collection tests, then suite, PASS. Step 5: commit.
