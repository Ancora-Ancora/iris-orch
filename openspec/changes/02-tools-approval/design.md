# Design

## Context

See proposal.md - Why. `iris-app` already has what the Turn stands on: `LLMProvider.complete(messages, tools=None) -> LLMResponse`, where both Providers read tool calls into `ToolCall(id, name, arguments)` but ignore `tools` and send only `role` and `content`; `parse` with one-line errors; a `Store` with one method per operation. `openai_provider` reports `tool_calls` whenever a call is present, also for a truncated answer; `anthropic_provider` already maps `max_tokens` to `length`. The signatures in the *Contratti* of `materiali/L9-materiali/spec-02_tools_approval.md` are fixed and may not be widened, not even with an optional parameter.

## Goals / Non-Goals

**Goals:**
- One place each for: the rules on text and JSON from the model, the run of a call, the question to the person, the Turn.
- The next step's loop can reuse registry, gate and the handling of calls unchanged.

**Non-Goals:**
- No change to the fixed signatures, to `parse_with_retry`, `llm_hello` or `AgentResponse` (which stays out of the Turn).
- No vendor strict mode for arguments: the registry is the check, the same on both vendors.
- No cleaning or repair of the model's text: it is refused with a reason.

## Decisions

- **Text rule in `iris/schemas/text.py`.** `invisible(text)` returns the code of the first refused character, `is_blank(text)` says whether nothing is visible. Refused, by Unicode category: `Cc` except `\n` and `\t`, `Cf` except `U+200C`/`U+200D`, `Cs`, `Zl`, `Zp`. Blank counts as invisible also the joiners, variation selectors and the fillers `U+115F`, `U+1160`, `U+2800`, `U+3164`, `U+FFA0`. `domain.Text` applies both through a validator that runs before stripping, so a refused character at the edge is reported, not stripped. Alternative: `str.isprintable()`. Rejected: it refuses line feeds and no-break spaces and accepts `U+3164`. Cost: regional flags (tag characters) are refused.
- **Problems in `iris/harness/problems.py`.** `describe(problems) -> str` joins at most 10 problems with `; `, each on one line and cut to 200 characters with `…`, then `and N more problems`. `one_line` moves there (still importable from `output_parser`). `duplicate_keys(text) -> list[str]` decodes with an `object_pairs_hook` that collects repeated names and returns an empty list when the text is not JSON or is too deep: the validator reports those. `parse` puts duplicates before the schema's problems. Both `parse` and the registry use this module.
- **Argument errors are our own sentences.** `jsonschema` messages repeat the received value (`5 is not of type 'string'`), which our errors never do. The registry maps each error's keyword to a text (`missing`, `unknown field`, `must be a string`, `must be one of ...`, otherwise `does not satisfy <keyword>`), prefixed by the argument's path. `Draft202012Validator`, version `>=4.20,<5`. `json.loads` also accepts `NaN` and `Infinity`: they are refused through `parse_constant`.
- **Neutral tool format for the Gateway**: `{"name", "description", "parameters"}` per Tool, built by the Turn from `registry.specs()`, without the Risk level. OpenAI gets `{"type": "function", ..., "strict": False}` (strict is stated because the Responses API requires a choice, and strict schemas do not allow optional arguments); Claude gets `input_schema`.
- **Outcome as message text.** Success: the content as it is. Failure: `ERROR: <error>`. Denial: `DENIED: the person did not approve; the action was NOT performed`. `ToolResult.error` stays exactly `DENIED`. The `tool` message has no error field in the course contract, so Claude's `is_error` is not used.
- **Vendor translation.** OpenAI: a `function_call` item per call and a `function_call_output` per outcome, the assistant's text as its own item only when not blank. Claude: one assistant message with an optional text block and the `tool_use` blocks, then one user message grouping consecutive `tool` messages as `tool_result` blocks. Claude wants `input` as an object: arguments that do not decode to one become `{}` (the error outcome already tells the model what was wrong).
- **Claude's second request.** The documentation asks for the same `tools` with `tool_choice: none`, while the course wants a request without Tools and the signature cannot say "present but off". The provider rebuilds the minimum from the conversation: each name already called, with an open object schema, and `tool_choice: {"type": "none"}`. Claude's reasoning blocks are not kept; leaving them all out is allowed, and the second request only reports outcomes. Alternative: an opaque vendor field in messages and Canonical response. Rejected: it widens a fixed contract for one vendor. To be reviewed with the loop.
- **Finish reason, OpenAI only.** `tool_calls` when the status is `completed` and calls are present; an incomplete answer keeps `length`, `content_filter` or `other`.
- **Which answers may act.** The Turn runs calls unless the finish reason is `length`, `content_filter` or `other`.
- **Recipient.** `send_message(to, text, channel?)`: filter by channel when given, then the unique Contact with exactly that name (case-folded), otherwise the unique one found by `find_contacts`. `channel` is needed because a person on two channels is two Contacts with the same name. Two Contacts equal in name and channel cannot be told apart and stay an error.
- **Tools are built on a store.** `build_registry(store) -> ToolRegistry` in `iris/tools/__init__.py`; one module per Tool with `SPEC` and `make(store)`. All schemas have `additionalProperties: false` and `minLength: 1` on mandatory texts.
- **Date of a reminder.** `domain.parse_instant(text) -> datetime` exposes the existing ISO 8601 rule, so the Tool and the schema cannot disagree.
- **Simulated pages.** `iris/mock_backend/search.py` holds a handful of pages with `example.com` addresses and keywords in Italian and English; a page matches when a word of at least 3 letters of the query is in it, ranked by number of matches, ties in declared order. The outcome is `{"simulated": true, "results": [...]}`.
- **Outbox in `Store`.** `add_message(contact_id, text)` and `list_messages()`, a `Message` schema (`id`, `name`, `channel`, `address`, `text`), key `messages` in the snapshot. It has no date and does not advance the clock.
- **Fallback answer.** When the second answer has no visible text, the Turn writes one line per call (`send_message: denied`), so the person always learns what happened.
- **Effects** are the difference between the store's snapshots before and after the Turn, printed from a `finally`, so a failed or interrupted run still shows them.
- **Date line shared.** `local_now()` and `date_line(now)` move from `structured_hello` to `iris/harness/now.py`; `structured_hello` keeps its name `_now` and its output.

## Contract

N/A - no dependent repos touched.

## Module design

### iris/tools/registry

- **Interface**:
  - `ToolRegistry()`; `register(spec: ToolSpec, fn: Callable) -> None`: `ValueError` when the declaration is incomplete, the name taken, the schema invalid or a critical `fn` has no callable `preview`; nothing is registered then.
  - `specs() -> list[ToolSpec]`, in order of registration.
  - `execute(call: ToolCall) -> ToolResult`: checks the arguments, calls `fn(**arguments)` and expects text; raises nothing but `KeyboardInterrupt`. It does not ask for approval.
  - `check(call) -> ToolResult | None`: the error outcome `execute` would give before running (unknown name, arguments, and for a critical Tool a `preview` that fails), or `None`. No effect.
  - `preview(call) -> str`: the real effect of a checked critical call, for the person.
  - `risk(name) -> RiskLevel | None`.
  - A critical `fn` is a callable object: `fn(**arguments)` acts, `fn.preview(**arguments)` describes or raises, without effects.
- **Seam**: the module file; Tools are the adapters, registered by `build_registry(store)`.
- **Rejected**: the gate inside the registry, with `execute` asking by itself: impossible to bypass, but registry and gate would depend on each other, and a later step that already asked would ask twice; a prepared call (`prepare(call).run()`) given to the gate: runs exactly what was seen, but changes the type `request` takes in the course contract.
- **Callers**: the Turn, the gate; later the loop, and Tools declared outside our code (MCP).

### iris/gates/approval

- **Interface**: `ApprovalGate(registry, ask=ask_on_terminal)`; `requires_approval(call) -> bool` (true for critical and for unknown Risk levels); `request(call) -> bool` (shows `registry.preview(call)`, returns the answer; a preview that fails is a no). `ask: Callable[[str], bool]` gets the description. `ask_on_terminal` refuses when standard input or standard error is not a terminal, discards what was typed before the question (`termios.tcflush`, where the platform has it), writes to standard error, reads one line, and takes a line without its end, end of input or an interruption as no; `deny_all` is the `--nega` answer.
- **Seam**: `ask`, with two real adapters (terminal, `--nega`) and the tests' and demo's own.
- **Rejected**: the gate receiving a description instead of the call: the contract fixes `request(call)`.
- **Callers**: the Turn; later the loop, and the deferred work with another `ask`.

### iris/harness/tool_turn

- **Interface**: `run_turn(provider, messages, registry, gate) -> TurnResult(answer: str, outcomes: tuple[Outcome, ...])`, `Outcome(call: ToolCall, result: ToolResult)` in the order asked. One or two requests, never more; the caller's `messages` are not modified; `ProviderError` passes through, also after Tools have run. `MAX_CALLS = 8`. Logger `iris.harness.tool_turn`, INFO, `call 1/2: send_message denied`.
- Order per call: limit and finish reason, `check`, `requires_approval`/`request`, `execute`.
- **Seam**: the module file; provider, registry and gate are passed in.
- **Rejected**: a `Turn` object with steps the caller drives: every caller would have to repeat the order that keeps critical calls safe.
- **Callers**: `tools_hello`, `demo_strumenti`; the loop. It is the only place allowed to call `registry.execute`: a test checks the package's source.

## Risks / Trade-offs

- [Code that calls `registry.execute` directly skips the gate] → only the Turn does, checked by a test.
- [Claude may refuse the rebuilt declaration, or OpenAI a call sent back without its reasoning] → neither can be tried without credentials; the translation is confined to each provider, and the live runs are the first check.
- [On Claude duplicate arguments are invisible: the SDK delivers them decoded] → accepted; the person still sees the real recipient and text.
- [The contact is looked up twice, for the question and for the sending] → nothing changes the store in between: calls run one at a time.
- [IRIS may still word an outcome wrongly] → the effects printed by the program are the truth.
- [Saved notes vanish at the end of the run] → the effects line says so; persistence comes with memory.
