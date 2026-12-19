# 04-context-b Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS holds a long Conversation: earlier Runs stay in the Context, the older part is compacted with its original archived, a Restart from a clean Context replaces the budget error when it can, and `iris.chat` uses all this at the terminal.

**Architecture:** `ContextManager` keeps the finished Runs and one checkpoint `(n, messages)`; `build` renders the transcript, compacts, restarts, measures. Pure functions live in `iris/harness/compaction.py`. The manager reaches the model through one callable, `complete`, and the Risk level through another, `risk`. `iris/harness/loop.py` does not change.

**Tech Stack:** Python 3.13, dataclasses, pytest. No new dependency.

**Spec:** `openspec/changes/04-context-b/proposal.md`, `openspec/changes/04-context-b/specs/` (context, agent-loop, configuration, cli, identity), `openspec/changes/04-context-b/design.md` (binding: Decisions and Module design). Domain: orchestrator `GLOSSARY.md` (Conversation, Protected, Compaction, Restart, Handoff, Archive, Excerpt), ADR-0006, ADR-0007.

## Global Constraints

- Worktree for every task: `/home/pc/source/repos/iris/.worktrees/04-context-b/app` (branch `change/04-context-b`). Python: `.venv/bin/python` there. Never run `-m live`. Never open anything under `materiali/`.
- `.venv/bin/python -m pytest -q` stays green (955 passed, 18 deselected before this change; about 8 s). Tests never hit the network.
- `iris/harness/loop.py`, `iris/gates/`, `iris/providers/`, `iris/tools_hello.py`, `AgentRun`, `Turn` and `Usage` do not change. Every contract listed in `CLAUDE.md` keeps its signature.
- Course signatures: `ContextManager.build(run: AgentRun, extra: list = None) -> list[Message]`; `.compact(messages: list[Message]) -> list[Message]`; `.should_compact(messages: list[Message]) -> bool`; `.restart(goal: str, run: AgentRun) -> list[Message]`; `Handoff(goal, done, pending, artifacts, archive_ref)`.
- Constructor: `ContextManager(system, policy=ContextPolicy(), archive=None, *, complete: Callable[[list[dict]], LLMResponse] | None = None, risk: Callable[[str], RiskLevel | None] | None = None)`.
- Defaults: share 0.8, recent messages 6, share 1 = compaction off (Restart still active).
- Summary and Handoff are messages with role `user`, never `system`, never pinned.
- Exact texts (`{refs}` joined by `, `):
  - summary, first line: `[summary of the earlier conversation, written by the model. The original is archived: {refs}; read details with read_archive]`
  - Handoff, first line: `[restart: the conversation goes on from a clean context. The previous one is archived whole: {ref}; read details with read_archive]`
  - Handoff body: `Goal: the request in progress, below.` (or `Goal: {goal}` when the goal is not the request in progress); `Already done (from the record):`; `Produced:`; `Left to do (the model's estimate, not verified):` with the text on the next lines, or the one line `Left to do: not available.`; an empty list is the one line `- nothing`.
  - action line: `- {name}({arguments}): {status}` with status `done`, `denied` or `failed`, on one line of at most 200 characters: only the arguments are shortened, ending in `…`.
  - warnings (logger `iris.harness.context_manager`): `the conversation was not summarised: {reason}`; `restart: the conversation goes on from a clean context; details may now be only in the archive ({ref})`.
  - info: `compaction: {k} messages archived as {ref}, summary of about {t} tokens`. A log line never holds conversation text.
- Files and commits in English. The implementer commits with the message given per task, and never pushes.

## Review Focus

1. The same Run built twice after a compaction, a failed summary or a Restart: same messages, no second model call, no second archived text (tests in Tasks 5 and 6).
2. One Turn with several calls, one of them denied or critical, across the cut: never an outcome without its call, never a call without its outcome (tests in Tasks 2, 5 and 6).
3. A pipe with invalid UTF-8, a last line without a newline, or Windows line ends: the chat goes on and the text reaches the provider sendable (test in Task 9).
4. A summary that repeats a label, claims actions or carries control characters changes neither the references nor what `done` lists (tests in Tasks 5 and 6).
5. Ctrl-C while a summary is being written ends the chat in order, and is never counted as a failed summary (tests in Tasks 5 and 9).

---

### Task 1: [iris-aex.8.1] Handoff record, new context measures, budget error prefix

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.1 04-context-b: Handoff, measures of compactions and restarts, budget error prefix`

**Files:** Modify `iris/schemas/context.py`, `tests/test_context_schemas.py`.

**Produces** (`iris/schemas/context.py`):
- `@dataclass(frozen=True) Handoff(goal: str, done: list[str], pending: str | None, artifacts: list[str], archive_ref: str)`; `pending` None means not available.
- `ContextMeasures(requests=(), compactions: int = 0, restarts: int = 0, summaries: Usage = Usage(0, 0))`; `peak` and `total` as today.
- `measures_as_dict` adds `"compactions"`, `"restarts"`, `"summaries": {"input_tokens", "output_tokens"}` after today's keys.
- `BUDGET_EXCEEDED = "context budget of "`, the start of the message of `ContextBudgetExceeded`, whose text does not change.

- [ ] Step 1: tests: field order of `Handoff`; defaults of `ContextMeasures`; the dictionary of measures with 1 compaction, 2 restarts and `Usage(7, 3)` equals the expected literal and passes `json.dumps`; `str(ContextBudgetExceeded(2, 1)).startswith(BUDGET_EXCEEDED)`.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. A test that compares the whole `context` object of `--trace` is extended with the new keys. Step 5: commit.

### Task 2: [iris-aex.8.2] Pure functions of compaction

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.2 04-context-b: pure functions of compaction`

**Files:** Create `iris/harness/compaction.py`, `tests/test_compaction.py`.

**Consumes:** `Message`, `Handoff` (`iris/schemas/context.py`); `one_line` (`iris/harness/problems.py`); `Outcome` (`iris/harness/tool_turn.py`).

**Produces** (no state, no I/O, no logging):
- `groups(messages: Sequence[Message]) -> list[list[Message]]`: an assistant message with calls plus the `tool` messages right after it; any other message alone.
- `is_pending(group) -> bool`: a call id with no `tool` message in the group.
- `Split(NamedTuple)`: `head, replaced, kept, recent`, lists of `Message`; `split(messages, keep_recent: int) -> Split`: `head` = leading `system` messages; `recent` = the last `keep_recent` others, extended back to the start of a group; before it, a group that is pending or holds a pinned message goes whole to `kept`, the rest to `replaced`; order is kept in each list.
- `render(messages) -> str`: per message `--- {role} ---`, the content, then one line `call {name}({arguments})` per call; joined by `\n`.
- `summary_message(text: str, refs: Sequence[str]) -> Message`; `handoff_message(handoff: Handoff, *, goal_below: bool) -> Message`, with the exact texts above.
- `action_line(outcome: Outcome) -> str`: the action line above.
- `summary_request(messages) -> list[Message]` and `pending_request(goal: str, messages, max_tokens: int) -> list[Message]`: one `system` message with the instructions, one `user` message with the rendered part. The first uses the instructions of design.md (*Summary request*), as the constant `SUMMARY_INSTRUCTIONS`; the second asks, under the same rules, only what is still left to do for the goal, in at most 100 words (`PENDING_INSTRUCTIONS`), and renders the newest messages whose whole request fits `max_tokens` (possibly none).

- [ ] Step 1: tests:
  - groups of user, assistant with three calls and three outcomes, assistant: sizes 1, 4, 1.
  - `split` with `keep_recent` 2 falling on the third outcome: the whole group of 4 is in `recent`; `keep_recent` 0 gives an empty `recent`; larger than the list gives everything in `recent`; only leading system messages are `head`.
  - a pending group and a group where only one outcome is pinned are whole in `kept` (AC7); two outcomes with the same call id stay with their call.
  - `render` of an answer with a call and its outcome equals the expected literal.
  - the summary with `["arc-1", "arc-3"]` and the Handoff (empty lists and `pending` None; then full) equal the expected literals; role `user`, not pinned.
  - `action_line` with 5 000 characters of arguments: 200 characters, ends with `): done`, holds `…`; with newlines in the arguments: one line.
  - `pending_request`: never above `max_tokens` by `message_tokens`, newest messages preferred, order kept.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Step 5: commit.

### Task 3: [iris-aex.8.3] Settings of compaction and budget override

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.3 04-context-b: settings of compaction, context budget from the command line`

**Files:** Modify `iris/config.py`, `.env.example`, `README.md` (Configuration), `CLAUDE.md` (Configuration), `tests/test_config.py`, `tests/conftest.py` (`ENVIRONMENT_VARIABLES`).

**Produces:**
- `Settings.compact_threshold: float = 0.8`, `Settings.keep_recent: int = 6`, defaults taken from `ContextPolicy()`.
- `load_settings` accepts the override key `context_max_tokens` for `IRIS_CONTEXT_MAX_TOKENS`.
- `context_policy(settings: Settings) -> ContextPolicy`, with the four values from the settings.

Rules: the share matches ASCII digits with an optional `.` and digits, and is at most 1, else `ConfigError("IRIS_COMPACT_THRESHOLD must be a number from 0 to 1")`; the recent messages are ASCII digits, else `ConfigError("IRIS_KEEP_RECENT must be a whole number, 0 or more")`. An empty value counts as unset.

- [ ] Step 1: tests: defaults; `IRIS_COMPACT_THRESHOLD=1` in the environment with `IRIS_KEEP_RECENT=0` in `.env`; `0`, `0.5`, `1.0` accepted; `1.5`, `-0.1`, `0,8`, `nan`, `1e-1`, `.8`, `٠` refused naming the setting; `-1`, `due`, `1.5` refused for the other; the override wins over the environment and `0` names `IRIS_CONTEXT_MAX_TOKENS`; `context_policy` carries the four values.
- [ ] Step 2: run, expect FAIL. Step 3: implement, document both settings (what they do, default, 1 = off). Step 4: whole suite PASS. Step 5: commit.

### Task 4: [iris-aex.8.4] Conversation of several Runs

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.4 04-context-b: the context manager keeps the earlier Runs of a Conversation`

**Files:** Modify `iris/harness/context_manager.py`, `tests/test_context_manager.py`.

**Produces:** the `risk` parameter; `keep(run: AgentRun, *, protected: bool = False) -> None`; internally, a transcript (every message after the head) rendered from the records, which only grows.

Rules:
- `keep`: `RuntimeError` when no request is open; `ValueError` when `run.final_message` or `run.stop_reason` is None. A last Turn without outcomes (no calls, or calls never handled) is replaced by an assistant message with `final_message`; after a Turn with outcomes `final_message` is appended. Then no request is open: `build` raises `RuntimeError` until `start`.
- Pinned: head; the open request; a kept request only if `protected`; every message of a Turn that holds a `DENIED` outcome, or a successful call for which `risk(name)` is `CRITICAL` or no `risk` was given.
- A Turn that is Protected because of a denial or a known `CRITICAL` call keeps its results whole (no Excerpt). With no `risk` given, Excerpts work as today.
- Measures cover the Conversation. `start` without `keep` goes back to the state after the last `keep`, measures included.
- The prefix reused compares `as_provider_dict` forms, across Runs.

- [ ] Step 1: tests:
  - a first Run with a note then an answer, kept; second `start`: contents and roles are identity, first dated request, call, outcome, first answer, second dated request.
  - a Run stopped by the turn limit after a Turn with outcomes: its `final_message` is appended; a Run denied whose last Turn proposes a call never handled: no such call in the Context, the `final_message` in its place; a Run stopped as error with 0 Turns: request, then `final_message`.
  - the first request of the second Run reuses the whole last request of the first; with `protected=False` too (unpinning changes nothing sent).
  - pinned flags: request open, kept, kept protected; a Turn with a denied call and a saved note; a `CRITICAL` success; a `SIDE_EFFECT` success not pinned with `risk`, pinned without.
  - an oversized result of a `CRITICAL` call stays whole, and nothing is archived; an oversized `READ_ONLY` one becomes an Excerpt with or without `risk`.
  - errors: `keep` before `start`, twice, with an unfinished Run; `build` after `keep`.
  - the existing tests of this file and of `tests/test_loop.py` pass unchanged.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Step 5: commit.

### Task 5: [iris-aex.8.5] Compaction in the context manager

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.5 04-context-b: compaction into summaries, original archived first`

**Files:** Modify `iris/harness/context_manager.py`; create `tests/test_context_compaction.py`.

**Consumes:** Task 2's functions; Task 4's transcript. **Produces:** the `complete` parameter, `should_compact`, `compact`, the checkpoint.

Algorithm:
- `should_compact(messages)`: share below 1, and tokens of the messages plus the offered Tools strictly above `share * max_tokens`.
- `compact(messages)`, usable without `start`, in this order: `split`; return the messages unchanged when `complete` is None, or when `replaced` holds nothing but summaries and Handoffs written by this manager; a summary request above `max_tokens` is a failure and is not sent; archive `render(replaced)` as `compacted` (failure: unchanged); call `complete(as_provider_dict forms)`; refuse a text that is blank, with finish reason other than `stop`, with Tool calls, or whose summary message is not smaller (`message_tokens`) than what it replaces; return `head + [summary] + kept + recent`. The usage of every answer is counted, refused ones included. Any `Exception` of `complete` is a failure; `KeyboardInterrupt` propagates.
- References: the manager keeps, per summary or Handoff it wrote, its references; a new summary carries those of the ones it absorbs, in order, then its own. They are never read from text.
- `build`: messages = head + (checkpoint messages, or nothing) + transcript after the checkpoint. If `should_compact` and this transcript length was not already tried in vain: `compact`; a changed result becomes the checkpoint at the current length, an unchanged one marks the length as tried. Then extra items before the request in progress, then the budget check, then the measure. Extra items take no part in the share.
- `keep` with `protected=False` also unpins the request inside the checkpoint.

- [ ] Step 1: tests, with `complete` a function that records its requests:
  - AC3: a marked first request survives two compactions identical; AC11: last 6 equal before and after; AC7: three calls with outcomes across the cut all stay, and a denied Turn with a note stays whole; a performed `CRITICAL` Turn and a denied one, both old, are there word for word.
  - AC10: a fact missing from the summary is read with `archive.read(ref)` at the reference in the summary's first line; after a second compaction both references are there, oldest first, even when the model's text holds a fake label with `arc-99`.
  - summary position: right after the head, `always_include` included; the request sent to the model holds no Tools and no `pinned`.
  - failures, each leaving the Context equal to the uncompacted one, with one warning and no text of the conversation in it: provider error, blank, `length`, longer than the original, archive that fails (and then `complete` is never called), request above the budget (never sent).
  - building again: after a success and after a failure, same messages, no further call, no further archived text; after a failure, one more Turn gives one more attempt.
  - share 1: a Context of exactly the budget is sent whole without a summary; exactly at the share: no compaction, one token above: compaction.
  - usage: `measures.summaries` sums both answers, a refused one included; `measures.compactions` counts only successes; the reused prefix after a compaction is the Tools plus the head.
  - `KeyboardInterrupt` from `complete` propagates, and the next `build` works.
  - existing tests of the manager pass unchanged.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS. Step 5: commit.

### Task 6: [iris-aex.8.6] Restart from a clean Context with a Handoff

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.6 04-context-b: restart from a clean context with a Handoff`

**Files:** Modify `iris/harness/context_manager.py`, `tests/test_loop.py`; create `tests/test_context_restart.py`.

**Produces:** `restart(goal, run)`, used by `build` when the messages still exceed `max_tokens` after compaction, before extra items are placed.

Algorithm of `restart`:
1. With no request open, `start(goal, at=run.started_at)` first. A call of the Run without an outcome: `ValueError` (in `build` the case is checked before, and gives `ContextBudgetExceeded`).
2. Nothing unprotected to leave behind except a Handoff: `ContextBudgetExceeded`.
3. Clean Context: head, Handoff, every pinned group of the transcript in order, the request in progress last (once). Build it first with `pending=None`: above `max_tokens` → `ContextBudgetExceeded`, with nothing archived and no model call.
4. Archive the messages the request would have held, head included, as `compacted`; failure → warning and `ContextBudgetExceeded`.
5. Ask `complete(pending_request(...))` for what is left, unless it is missing or a summary request already failed at this transcript length; same refusals as a summary except the size; usage counted in `summaries`. If the Context with the estimate does not fit, go without it.
6. Commit the checkpoint at the current length, count the restart, log the warning, return the messages.

`done` = `action_line` of every handled call of all kept Runs and of `run`, in order. `artifacts` = `- {ref}: result of {name}` for each archived result, and `- {name}: {content}` on one line of at most 200 characters for each successful call whose risk is not `READ_ONLY`. `needed` in the error = the smaller of the whole request and the clean Context.

- [ ] Step 1: tests:
  - AC15: next request = identity, Handoff, Protected messages, request; within the budget; `archive.read` from the Handoff's reference, portion by portion, gives back every line of the previous Context.
  - AC16: a saved note, a denied message, a failed call, and an estimate that claims a reminder: `done` has exactly three lines with `done`, `denied`, `failed`; "reminder" appears only after `Left to do (the model's estimate, not verified):`.
  - a note saved in the first Run is in the Handoff of the third; a second Restart still lists everything, and archives a Context that holds the first Handoff.
  - model failing at every summary: the Restart happens, `Left to do: not available.`, and only one summary request is made in that `build`; without `complete` the same text.
  - AC17: Protected messages above the budget → `ContextBudgetExceeded`, no model call, nothing archived; a pending call → the same error in `build`, no Restart.
  - an archive that fails: the error, and a second `build` gives it again with no model call.
  - building again after a Restart: same messages, no further call or archived text; a further Turn is appended after the request.
  - a Protected denied Turn of the Run in progress appears once, with its outcomes.
  - in `tests/test_loop.py`: a whole Run that restarts after its second Turn has 3 Turns, `completed`, one `run_id`, no Tool run twice, and the messages sent hold no `pinned`; a token limit that Turns plus summaries would pass but Turns alone do not: not `max_cost`. Existing budget tests keep their assertions; where a clean Context now fits, only the set-up changes (e.g. a longer Protected request), never what is asserted.
- [ ] Step 2: run, expect FAIL. Step 3: implement. Step 4: whole suite PASS; `git diff main -- iris/harness/loop.py` is empty. Step 5: commit.

### Task 7: [iris-aex.8.7] Sample Conversation of 30 exchanges

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.7 04-context-b: sample conversation of 30 exchanges with a scripted model`

**Files:** Create `iris/harness/sample.py`, `tests/test_long_conversation.py`.

**Produces** (`iris/harness/sample.py`, used by the demo, the tests and the Live run):
- `EXCHANGES: tuple[Exchange, ...]`, 30 of `Exchange(request: str, answer: str, protected: bool = False)`, in English, invented content, deterministic; the first is a Protected instruction; three facts (`FACTS: tuple[str, str, str]`, distinctive strings such as an invented code, a date, a name) at different points, the first one early, among minor facts; the last request asks for the three facts.
- `SampleProvider(LLMProvider)`: answers each request in order; its last answer reports only the facts present in the messages it receives.
- `simulated_summary(messages: list[dict]) -> LLMResponse`: copies the sentences marked as facts (a marker in the text, e.g. `Fact: `), those of an absorbed summary included, newest first up to a fixed length; deterministic.
- `run_sample(policy: ContextPolicy) -> SampleResult`, through a real `AgentLoop`, `build_registry(Store(), archive)`, `FakeClock` and one `ContextManager`; `SampleResult` holds `measures`, `requests` (as the provider got them), `kept` (how many facts the last answer reports), `archive`, `answer`.
- `SAMPLE_POLICIES: tuple[tuple[str, ContextPolicy], ...]`: `off` (share 1, default budget), `on` (tight budget, share 0.8, 6 recent), `on, aggressive` (a lower share and fewer recent messages) which loses at least one fact.

- [ ] Step 1: tests: AC1 for `on`: at least 2 compactions, 0 restarts, every `RequestMeasure.tokens` and every summary request within `max_tokens`; AC2: the last request holds the instruction and the three facts, and the answer the three facts; AC4: `on` has lower total and peak than `off`, `summaries` is not zero, after each compaction `reused` equals Tools plus head and in all the others the previous request's tokens; `on, aggressive` keeps fewer than three facts, and the first one lost is found by reading the archive; two executions give equal measures.
- [ ] Step 2: run, expect FAIL. Step 3: implement, and tune the texts and the tight budget so that the facts above hold without special cases in the manager. Step 4: whole suite PASS. Step 5: commit.

### Task 8: [iris-aex.8.8] agent_hello: wiring, measures, warnings

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.8 04-context-b: agent_hello compacts, restarts and warns`

**Files:** Create `iris/run_output.py`; modify `iris/agent_hello.py`, `README.md`, `CLAUDE.md`, `tests/test_agent_hello.py`.

**Produces** (`iris/run_output.py`, shared with the chat; everything to standard error): `print_turn(turn)`; `stop_line(run) -> str`; `measures_line(measures) -> str`; `limits_warning(settings) -> str | None`; `context_log(verbose: bool)`, a context manager that puts one handler with format `[%(message)s]` on the loggers `iris.harness.context_manager` (warnings; from info with `verbose`) and `iris.harness.tool_turn` (only with `verbose`), and restores handlers and levels.

Exact texts:
- `[context: {n} requests, peak about {p} tokens, total about {t}; {c} compactions, {r} restarts, summaries {i}+{o} tokens]`
- `iris: warning: IRIS_MAX_TOOL_RESULT_TOKENS ({a}) is above half of IRIS_CONTEXT_MAX_TOKENS ({b}): one result may fill the context`, when `2 * a > b`, before the Run.

`agent_hello` builds the manager with `context_policy(settings)`, `complete=provider.complete`, `risk=registry.risk`. No call of `keep`.

- [ ] Step 1: tests: verbose lines and `--trace` keys of a Run of three requests; by default no line with `[context`; a Run that restarts shows exactly one line with `restart:` and its `arc-` reference and no compaction line by default, and the compaction line with `--verbose`; a provider that fails at the summary only: one line `the conversation was not summarised`, exit code of the Run unchanged; the limits warning at 2400 with the default threshold, none at 4000 and none by default, each warning once; handlers and levels restored. The provider of these tests tells summary requests by `tools is None` and `SUMMARY_INSTRUCTIONS`.
- [ ] Step 2: run, expect FAIL. Step 3: implement; in `README.md` describe compaction, Restart and the warnings in Usage and add the requirements to the map; in `CLAUDE.md` add `compact`, `should_compact`, `restart` and `Handoff` to the fixed contracts, and `keep`, `iris/harness/compaction.py` and `iris/run_output.py` to our own names. Step 4: whole suite PASS. Step 5: commit.

### Task 9: [iris-aex.8.9] iris.chat

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.9 04-context-b: iris.chat, a Conversation at the terminal`

**Files:** Create `iris/chat.py`, `tests/test_chat.py`; modify `README.md`, `CLAUDE.md`.

**Consumes:** `iris/run_output.py`, `context_policy`, `ContextManager.keep`, `BUDGET_EXCEEDED`.

Behaviour: `main(argv=None) -> int`. One provider, `Store`, Archive, registry, gate, manager and loop for the whole chat. Options `--model --identity --nega --verbose --max-turns --max-seconds --max-tokens --budget`; `--budget` is the override `context_max_tokens`. Per line:
- at a terminal read with `input`, prompt `you> ` (written to standard error when standard output is not a terminal); otherwise `sys.stdin.readline()` with no prompt, undecodable bytes replaced; unpaired surrogates become `U+FFFD`; surrounding blanks are removed; blank (`is_blank`), or only `!`, is ignored.
- `/exit` ends, `/context` prints `measures_line`; another line matching `/[^\s/]*` prints `unknown command {line}: use /context or /exit`.
- `!text`: prints `[protected]`, runs `text`, then `keep(run, protected=True)`.
- after each Run: the answer (`visible_only`) on standard output, flushed; `stop_line` only when the reason is not completed; with `--verbose` also `measures_line`; if the stop detail starts with `BUDGET_EXCEEDED`: `[the context is full: write a shorter message or open a new chat]`.
- end of input, `/exit` or `KeyboardInterrupt` anywhere: effects of the whole chat, exit 0, no stack trace. `ConfigError` from a Run: one `iris: ` line, effects, exit 1. Start-up errors as in `agent_hello`.
- Ctrl-C at the approval question stays a denial, as `ask_on_terminal` does today (ADR-0006); the next one ends the chat.

- [ ] Step 1: tests: one per scenario of the five chat requirements in `specs/cli/spec.md`; plus: options of `--help` hold none that approves; a pipe with invalid UTF-8, `\r\n` and a last line without newline; `/etc/hosts what is it?` is sent; `!` alone is ignored; `KeyboardInterrupt` raised by the provider in a Run, in a summary, and at the prompt; standard output holds exactly the answers; a fake terminal shows the prompt; `ConfigError` at the first request; the date of each request comes from its own Run.
- [ ] Step 2: run, expect FAIL. Step 3: implement; document the command in both files, and the Ctrl-C rule in `README.md`. Step 4: whole suite PASS. Step 5: commit.

### Task 10: [iris-aex.8.10] SOUL.md: memory of this Conversation

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.10 04-context-b: SOUL.md tells the memory of this Conversation`

**Files:** Modify `SOUL.md`, `tests/test_identity_files.py`.

Text: in *Boundaries*, add `- When a summary or a note about a restart names an archive reference and you need a detail it lacks, look it up there with the tool offered, before saying that you do not know.` In *What you cannot do yet*, the line becomes `- You have no memory of past conversations. You remember this one; its older parts may have moved to an archive, which you can read when the tool is offered.`

- [ ] Step 1: tests: both sentences in their sections; `each request stands alone` not in the file; the existing tests unchanged.
- [ ] Step 2: run, expect FAIL. Step 3: edit `SOUL.md`. Step 4: whole suite PASS. Step 5: commit.

### Task 11: [iris-aex.8.11] demo_contesto comparison and ripartenza, docs/context.md

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.11 04-context-b: demo of compaction and restart, docs/context.md`

**Files:** Modify `iris/demo_contesto.py`, `README.md`, `CLAUDE.md`, `tests/test_demo_contesto.py`; create `docs/context.md`.

- No argument: one Markdown table from `SAMPLE_POLICIES`, a row per configuration, columns `configuration | budget | share | recent | requests | total | peak | reused | compactions | restarts | summaries | facts kept`; then, for the configuration that loses facts, the first fact lost, the exchange after which no request holds it any more, and the archive reference where it still is. Exit 0.
- `ripartenza`: a scripted Run that saves a note and reads large results until it restarts, then answers; prints the Handoff as the model receives it, `restarts: 1`, `peak: {p} of {budget}` and the stop line.
- `archivio` and `budget` as today; an unknown scenario exits 2.
- `docs/context.md`: what is Protected and why; what a Compaction and a Restart do; the table, identical to the demo's output; where the first fact is lost, and that this depends on the simulated summary, not on a real model.

- [ ] Step 1: tests: one per scenario of *Context demo without a key*; the table in `docs/context.md` equals the lines the demo prints; the lost fact is read back from the named reference; the missing-argument case leaves the usage errors.
- [ ] Step 2: run, expect FAIL. Step 3: implement, write the document. Step 4: whole suite PASS. Step 5: commit.

### Task 12: [iris-aex.8.12] Live run of a long Conversation

Worktree: `.worktrees/04-context-b/app`. Commit: `iris-aex.8.12 04-context-b: live run of a long conversation, written and not run`

**Files:** Create `tests/live/test_live_long_context.py`; modify `docs/live-runs.md`.

Same shape as `tests/live/test_live_context.py` (per-Provider fixture, skip without credentials, `pytestmark = pytest.mark.live`): the requests of `EXCHANGES` with the tight budget of `SAMPLE_POLICIES`, `complete=provider.complete`, `keep` after each Run; asserts at least one compaction, every request within the budget and the marked instruction in the last request; prints peak, total, summaries, facts kept, and the cached tokens. The cached tokens are read by wrapping the method of the SDK client (`provider._client.responses.create` or `.messages.create`) inside the test: `usage.input_tokens_details.cached_tokens` or `usage.cache_read_input_tokens`, `not reported` when missing. `docs/live-runs.md` gets a section like that of `04-context-a`, with `Outcome: pending credentials.`

- [ ] Step 1: write the test and the section. Step 2: `.venv/bin/python -m pytest -m live --collect-only -q` lists it for both Providers; the default run deselects it; `tests/test_live_collection.py` passes. Step 3: a unit test of the cached-token reading with fake usage objects, both shapes and the missing case, in the default suite. Step 4: whole suite PASS. Step 5: commit.
