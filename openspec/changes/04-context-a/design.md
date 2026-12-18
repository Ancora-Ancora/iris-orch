# Design

## Context

See proposal.md - Why. What the approach stands on in `iris-app`:
- `iris/harness/loop.py` keeps a `messages` list and sends it at two places: every Turn, and the final request after a Denial. `Turn` (ADR-0007) already holds the calls, the whole `ToolResult`s and the text, so the conversation can be rebuilt from `AgentRun.turns`; the request and the identity are not in the record, and the course forbids new fields.
- `Outcome.message` (`iris/harness/tool_turn.py`) is the only place that turns a `ToolResult` into the text the model reads (content, `DENIED: ...`, `ERROR: ...`).
- Both Providers hoist every `system` message to the top of the request, joined with a blank line, wherever it stands in the list.
- `agent_hello` and `tools_hello` append `date_line(now)` to the identity; only `agent_hello` changes.
- Error outcomes are already bounded and printable (`describe` in `problems.py`); only successful contents are unbounded and unchecked.

The course fixes the signatures in `materiali/L11-materiali/spec-04_context.md`, *Contratti*; constructors are free.

## Goals / Non-Goals

**Goals:**
- One place decides what the model receives; the loop only says which Run and which Tools.
- `04-context-b` adds protection, compaction and restart inside the same module, with the Archive already there.
- Everything is provable with scripted models and small policies, without network.

**Non-Goals:**
- No `compact`, `should_compact`, `restart` or `Handoff`, not even as stubs.
- No Context for `run_turn`, `llm_hello` or `structured_hello`.
- No Archive on disk, no tokenizer, no provider cache settings.

## Decisions

- **`Message`** (`iris/schemas/context.py`), frozen: `role, content, tool_call_id: str | None = None, pinned: bool = False, tool_calls: list[ToolCall]` (empty by default). `as_provider_dict(message)` gives exactly today's dictionaries (`tool_calls` only when there are calls, `tool_call_id` only for `tool`), never `pinned`. The identity is built pinned; nothing else uses `pinned` in this change.
- **`ContextPolicy`**, frozen, course fields in course order: `max_tokens=100_000, compact_threshold=0.8, always_include: tuple[str, ...] = (), keep_recent=6, max_tool_result_tokens=2_000`. All five exist now because their order is contract; `compact_threshold` and `keep_recent` are validated and documented as used from `04-context-b`. `ValueError` for `max_tokens < 1`, a threshold outside 0–1, `keep_recent < 0`, `max_tool_result_tokens < 500` (a line of 200 characters of 4 bytes is 267 tokens, so a bounded read always holds at least one line and its note). `always_include` holds texts sent as system messages right after the identity.
- **Token estimate** (`iris/harness/tokens.py`): `estimate(text) = ceil(bytes / 3)`, with the bytes of `text.encode("utf-8", "surrogatepass")` so the estimate never raises. A message costs 4 + its content; each call 4 + id, name and arguments; a tool outcome also its call id; a Tool declaration `estimate(json.dumps(declaration, ensure_ascii=False))`. Documented limit: dense text (digits, base64) may be underestimated. Alternative: characters / 4. Rejected: it underestimates Italian and any non-Latin text.
- **Order of the Context**: identity, `always_include`, extra items, the person's message, then for each Turn the assistant message with its calls and one `tool` message per outcome. Extra items are `Message`s of role `user`; another role is a `ValueError` (a system message would be hoisted into the stable prefix).
- **Date**: `start(request, at=...)` composes the person's message once, `date_line(at) + "\n\n" + request`, with the Run's `started_at`: the model and the trace read the same instant. `agent_hello` drops its own `_now`. Alternative: a second system message. Rejected in the grill: hoisted before the conversation, it would invalidate the cached history at every new request of a chat.
- **Archiving inside `build`**: for each successful outcome whose content estimates above the threshold (strictly), `save(content, "tool_result")` once; the Excerpt is remembered by `(run_id, Turn index, position)`, so later builds reuse it. Call ids are not the key: providers do not promise them unique across Runs. A failing `save` is logged as a warning, nothing is remembered, and the next build tries again. The Run's `ToolResult` is never changed.
- **Excerpt text**: first line `[archived result <ref>: <n> lines, about <t> tokens; the first <k> lines follow. Read on with read_archive(ref="<ref>", offset=<k>)]`, plus `Lines longer than 200 characters were split.` when it happened, then the first lines up to 200 estimated tokens, at least one. The instructions live here and in the Tool's description; `SOUL.md` does not change.
- **Archive** (`iris/harness/context_archive.py`): `ContextArchive(max_read_tokens=2_000)`, a dictionary in memory; references `arc-1`, `arc-2`, ..., opaque for the model and predictable for the scripted demo. `save` splits on `"\n"` only, then every line into pieces of 200 characters. `read` returns the stored lines joined by `"\n"`; only when the cap cuts the portion it ends with `[cut: lines <a>-<b> of <n>, counting from 0; read on with offset=<b+1>]`, counted within the cap. `KeyError` for an unknown reference, `ValueError` for `offset` past the end or negative, `limit < 1`, or a `kind` other than `tool_result` and `compacted`.
- **`read_archive`** (`iris/tools/read_archive.py`): `SPEC` (read-only; `ref` required, `offset` integer ≥ 0 default 0, `limit` integer ≥ 1 default 200) and `make(archive)`; it turns `KeyError` into `ToolError("unknown archive reference <ref>")`, since the text of a `KeyError` is only its quoted key. `build_registry(store, archive=None)` adds it, last, when an Archive is given. It is always offered in the loop: adding it only when needed would change the Tool list, and so the prefix.
- **Budget**: `build` sums Tools offered and messages; over budget it drops extra items from the last, then raises `ContextBudgetExceeded(needed, budget)`, text `context budget of <budget> tokens exceeded: about <needed> needed`. Nothing is measured for a Context that was not built.
- **Loop**: one private helper for both requests: `context.offer(tools)`, `context.build(progress)`, `provider.complete([as_provider_dict(m) ...], tools)`. Limits are still checked before it. `ContextBudgetExceeded` becomes `finish(ERROR, str(error), "I stopped before finishing: the context does not fit its budget.\n" + happened)`; after a Denial it is logged as a warning and gives today's fixed answer, stop `denied`.
- **Measures**: `RequestMeasure(tokens, reused)` per built Context. `reused` is 0 for the first request or when the Tools offered differ from the previous request; otherwise the Tools' tokens plus those of the leading messages equal to the previous ones. Each build logs `context <n>: about <t> tokens, <r> reused` at info level, which `--verbose` shows as it already does for the calls; the summary line is `[context: <n> requests, peak about <p> tokens, total about <t>]`. `--trace` prints `{**run_as_dict(run), "context": measures_as_dict(...)}`; `run_as_dict` does not change.
- **Unsendable characters** (`iris-87i`): in `registry.execute`, every code point `U+D800`–`U+DFFF` of a successful output becomes `U+FFFD`. One place, so `tools_hello` is covered too, and Archive, trace and model read the same text.
- **`demo_contesto`**: `archivio` registers a scripted `read_report` Tool (400 lines, the detail at line 237), threshold 2 000: the model calls it, reads `arc-1` around the detail, answers. `budget`: an identity above a budget of 500. The demo without arguments is left to `04-context-b` (the 30-turn comparison), so today a scenario is required.

## Contract

N/A - no dependent repos touched.

## Module design

### iris/harness/context_manager

- **Interface**: `ContextManager(system: str, policy: ContextPolicy = ContextPolicy(), archive: ContextArchive | None = None)`; without an archive it makes its own, with the policy's threshold as read cap. An archive whose `max_read_tokens` exceeds that threshold is refused with a `ValueError`: its reads would be archived again. `start(request: str, *, at: datetime) -> None` begins a Run; `offer(tools: list[dict] | None) -> None` says which Tools go with the next request; `build(run: AgentRun, extra: list | None = None) -> list[Message]`, pure on the Run, raising `ContextBudgetExceeded`, and `RuntimeError` before `start`. `measures` gives the `RequestMeasure`s since the last `start`, with `peak` and `total`. Order: `start` once per Run, `offer` when the Tools change, `build` once per request sent. One manager serves several Runs, one after the other; its Archive lasts as long as it does.
- **Seam**: `build`, the course contract; one implementation. The Archive is passed in (the failing one of the tests is its second adapter).
- **Rejected**: a new manager per Run through a factory (the history between Runs of the coming chat would need another owner); a log of messages fed by the loop (two copies of the history, and the loop still accumulates, against AC5); Tools as a parameter of `build` (the signature is fixed); counting always the full Tool list (wrong size and prefix for the request after a Denial).
- **Callers**: the loop, `agent_hello`, `demo_contesto`; then `04-context-b` (compaction and restart inside it, `iris.chat`) and the memory step (through `extra`).

### iris/harness/context_archive

- **Interface**: `ContextArchive(max_read_tokens: int = 2_000)`, `save(content: str, kind: str) -> str`, `read(ref: str, offset: int = 0, limit: int = 200) -> str`, errors as above; `size(ref) -> tuple[int, int, bool]` (lines, estimated tokens, whether lines were split) for the Excerpt.
- **Seam**: `save` and `read`, the course contract; a later step may put a file behind them.
- **Rejected**: the cap inside the Tool only (another caller of `read` could bring an oversized text back); an Archive on disk now (where to put it and when to delete it are questions of the memory step).
- **Callers**: the context manager, `read_archive`; then compaction and restart.

### iris/harness/loop (constructor)

- **Interface**: `AgentLoop(provider, registry, gate, context: ContextManager, *, controller=None, on_turn=None)`; `run(user_message) -> AgentRun` unchanged.
- **Seam**: `run`, unchanged.
- **Rejected**: keeping `system: str` beside an optional manager (two owners of the identity that may differ).
- **Callers**: `agent_hello`, `demo_ciclo`, `demo_contesto`.

## Risks / Trade-offs

- [The estimate is wrong for a text, and a request accepted here is too large for the provider] → the default budget is meant to be well under real windows; the provider's refusal already ends the Run as an error; the Live run records estimate and real tokens side by side.
- [Until `04-context-b`, a long Run stops instead of compacting] → the default budget is far above what 8 Turns of ordinary results need; the stop detail names both numbers.
- [The model ignores the Excerpt and answers from its first lines] → the Excerpt says first that it is partial; only the Live run can show it.
- [Reading an Archive uses Turns, and the limit is 8] → the Excerpt gives size and next line, so one targeted read is enough; the limit is configurable.
- [The person's message now starts with a line they did not write] → it is the same line the identity held, and the trace never claims the person wrote it.
- [The course's contract tests may build the manager differently] → constructors are free; the tests are run after the verify of `04-context-b` and differences are reported.
