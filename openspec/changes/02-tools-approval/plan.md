# Tools and approval gate: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS acts through five declared tools in one single turn, and no critical action happens without a person's yes at a terminal.

**Architecture:** A registry checks and runs the calls the model asks for; a gate asks the person about critical ones, showing the resolved effect; `run_turn` is the only place that joins model, registry and gate. Each provider translates tools, calls and outcomes to its vendor. One module owns the rule on visible text, another the rule on error texts, shared with the existing parser.

**Tech Stack:** Python >=3.12, pydantic v2, jsonschema (Draft 2020-12), openai (Responses API), anthropic (Messages API), pytest.

**Spec:** `openspec/changes/02-tools-approval/proposal.md`, `openspec/changes/02-tools-approval/specs/` (one delta per capability) and `openspec/changes/02-tools-approval/design.md`, in the orchestrator `/home/pc/source/repos/iris`. They are the binding authority.

## Global Constraints

- Worktree of every task: `/home/pc/source/repos/iris/.worktrees/02-tools-approval/app` (branch `change/02-tools-approval`). Work nowhere else; no merge, no push.
- Run Python as `.venv/bin/python` (3.13, already created). Whole suite: `.venv/bin/python -m pytest -q`; it must be green and without warnings at every commit.
- Commit message: `<bd-id> 02-tools-approval: <summary>`, ending with a blank line and `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Code, comments, printed text and commits in English. Lines up to 100 columns.
- Tests never hit the network. Never run `-m live`.
- Runtime dependencies: `openai`, `anthropic`, `pydantic`, `jsonschema>=4.20,<5`; dev: `pytest`. Nothing else.
- Fixed course contracts, not widened, not even with an optional parameter: `LLMProvider.complete(messages, tools=None)`, `parse(raw, schema)`, `parse_with_retry(provider, messages, schema, max_attempts=2)`, `ToolCall(id, name, arguments)`, `ToolSpec(name, description, parameters, risk)`, `ToolResult(call_id, content, error)`, `RiskLevel.READ_ONLY | SIDE_EFFECT | CRITICAL`, `ToolRegistry.register(spec, fn) -> None`, `.specs() -> list[ToolSpec]`, `.execute(call) -> ToolResult`, `ApprovalGate.requires_approval(call) -> bool`, `.request(call) -> bool`.
- Error texts: one line, at most 10 problems of at most 200 characters, never repeating the received value.
- The course's reference solution (`materiali/*/NN_*/` folders) must not be read or searched.

## Review Focus

- Standard input missing altogether (`sys.stdin is None`, as under a service): denied, no crash (Task 8).
- A call with an empty arguments string: an error outcome naming bad JSON, no crash (Task 6).
- A contact name holding a line feed: the question shows it on one line, so it cannot imitate the text or the prompt (Task 7).
- First message sent, second question interrupted: the first stays among the effects, the second is denied, the turn ends (Task 9).
- Ctrl-C while the model writes the second answer, after a message was sent: the effects are still printed (Task 11).

## File structure

| File | Responsibility |
|---|---|
| `iris/schemas/text.py` | which characters a text may hold, what counts as blank |
| `iris/schemas/domain.py` | `Text` uses the rule; `parse_instant`; `Message` |
| `iris/schemas/tools.py` | `RiskLevel`, `ToolSpec`, `ToolResult`, `ToolError` |
| `iris/harness/problems.py` | error texts: one line, bounded, duplicate keys |
| `iris/harness/tool_turn.py` | the single turn |
| `iris/harness/now.py` | current time and its line in the prompt |
| `iris/tools/registry.py` | declaration, check, run |
| `iris/tools/{recall,search_web,save_note,set_reminder,send_message}.py` | one tool each: `SPEC`, `make(store)` |
| `iris/tools/__init__.py` | `build_registry(store)` |
| `iris/gates/approval.py` | the question to the person |
| `iris/mock_backend/search.py` | simulated pages |
| `iris/tools_hello.py`, `iris/demo_strumenti.py` | commands |

---

### Task 1: [iris-aex.5.1] Visible-text rule

**Files:** Create `iris/schemas/text.py`, `tests/test_text.py`. Modify `iris/schemas/domain.py`, `tests/test_domain.py`.

**Interfaces — Produces:**
- `iris.schemas.text.invisible(text: str) -> str | None`: code (`"U+202E"`) of the first refused character, or `None`.
- `iris.schemas.text.is_blank(text: str) -> bool`.
- `iris.schemas.text.text_problem(text: str) -> str | None`: `"holds the invisible character U+202E"`, `"no visible character"`, or `None`; the invisible character is checked first.
- `iris.schemas.domain.parse_instant(text: str) -> datetime`: aware datetime, or `ValueError` with `not an ISO 8601 date and time` / `the timezone offset is missing`.

- [ ] **Step 1: Failing tests** in `tests/test_text.py`:

```python
@pytest.mark.parametrize("char", ["\u200b", "\x00", "\x1c", "\r", "\u202e", "\u2066", "\u2028", "\u2029", "\ufeff", "\ud800", "\U000e0041"])
def test_refused(char):
    assert invisible(f"a{char}b") == f"U+{ord(char):04X}"
    assert invisible(char + "a") == f"U+{ord(char):04X}"

@pytest.mark.parametrize("text", ["perché è così", "a\nb\tc", "👨\u200d👩\u200d👧", "می\u200cخواهم", "❤\ufe0f", "a\u00a0b"])
def test_accepted(text):
    assert invisible(text) is None and not is_blank(text) and text_problem(text) is None

@pytest.mark.parametrize("text", ["", "  \n\t", "\u200d", "\u200c\u200d", "\u3164", "\u2800", "\ufe0f", "\u115f\u1160\uffa0"])
def test_blank(text):
    assert is_blank(text) and text_problem(text) == "no visible character"
```

  and in `tests/test_domain.py`: for every `(cls, field)` of the existing `BLANK` list, `"\u200d"` is refused naming the field, and `"a\u202eb"` and `"\x1ca"` are refused with an error whose message contains the code; a `Note` with `tags: ["ok", "a\u200b"]` is refused on `tags`; a content with a line feed, a tab and a joined emoji is accepted unchanged; `parse_instant("2026-12-18T10:00:00+01:00")` equals that instant, `parse_instant` raises `ValueError` on `"domani"`, `"2026-12-18T10:00:00"` (message naming the offset) and `"1765000000"`.

- [ ] **Step 2:** `.venv/bin/python -m pytest -q tests/test_text.py tests/test_domain.py` → FAIL (module missing).
- [ ] **Step 3: Implement.** Refused by `unicodedata.category`: `Cc` except `\n` `\t`; `Cf` except `U+200C` `U+200D`; `Cs`, `Zl`, `Zp`. Blank: every character is whitespace, a joiner, a variation selector (`U+FE00`–`U+FE0F`, `U+E0100`–`U+E01EF`) or one of `U+115F U+1160 U+2800 U+3164 U+FFA0`. `domain.Text` keeps its `StringConstraints` (so `schema_instructions` does not change) and gains a `BeforeValidator` that raises `ValueError(text_problem(value))` for strings, before stripping, and passes other types through. `parse_instant` and the `Instant` validator share `_ISO_SHAPE`.
- [ ] **Step 4:** same command → PASS; then the whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.1 02-tools-approval: refuse invisible characters in domain texts`.

### Task 2: [iris-aex.5.2] Bounded errors and duplicate keys

**Files:** Create `iris/harness/problems.py`, `tests/test_problems.py`. Modify `iris/harness/output_parser.py`, `tests/test_output_parser.py`.

**Interfaces — Produces** (`iris.harness.problems`):
- `one_line(text: str) -> str` (moved; `from iris.harness.output_parser import one_line` keeps working).
- `describe(problems: Iterable[str]) -> str`.
- `duplicate_keys(text: str) -> list[str]`: distinct repeated names at any depth, in decoding order (inner objects first); `[]` when the text is not JSON or cannot be decoded; never raises.
- `validation_problems(exc: pydantic.ValidationError) -> list[str]`: `<field path>: <message>`, without the received value (moved out of `parse`).

- [ ] **Step 1: Failing tests** in `tests/test_problems.py`:

```python
def test_up_to_ten_problems():
    assert describe([f"p{i}" for i in range(10)]) == "; ".join(f"p{i}" for i in range(10))

def test_more_than_ten():
    assert describe([f"p{i}" for i in range(11)]).endswith("p9; and 1 more problem")
    assert describe([f"p{i}" for i in range(20000)]).endswith("p9; and 19990 more problems")

def test_long_problem_is_cut():
    assert describe(["x" * 100000]) == "x" * 199 + "…"
    assert describe(["x" * 200]) == "x" * 200

def test_one_line_each():
    assert describe(["a\nb", "c\x1bd"]) == "a b; c d"

def test_duplicate_keys():
    text = '{"a": 1, "a": 2, "b": [{"c": 1, "c": 1}], "a": 3}'
    assert duplicate_keys(text) == ["c", "a"]  # inner objects are decoded first
    assert duplicate_keys('{"a": {"b": 1}, "c": {"b": 1}}') == []

@pytest.mark.parametrize("text", ["", "no", "[" * 100000, '{"a": 1, "a":', '"\ud800"', "9" * 5000])
def test_duplicate_keys_never_raises(text):
    assert duplicate_keys(text) == []
```

  and in `tests/test_output_parser.py`: `needs_approval` given `true` then `false` → no value, error naming `needs_approval`; the same inside a fenced code block; a duplicate key together with a missing field → both named; `AgentResponse` with `actions` of 20000 numbers → error names `actions.0` and `actions.9`, not `actions.10`, ends with `and 19990 more problems`, shorter than 2500; an unknown field of 100000 characters → error of at most 200 characters ending in `…`.

- [ ] **Step 2:** run both files → FAIL.
- [ ] **Step 3: Implement.** Duplicates via `json.loads(text, object_pairs_hook=...)`, each reported by `parse` as `duplicate key: <name>` before the schema's problems; `parse` refuses when there is any duplicate even if the schema accepts. The catch-all branch of `parse` also goes through `describe`.
- [ ] **Step 4:** both files, then the whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.2 02-tools-approval: refuse duplicate JSON keys and bound error texts`.

### Task 3: [iris-aex.5.3] OpenAI provider with tools

**Files:** Modify `iris/providers/openai_provider.py`, `iris/harness/gateway.py` (docstring and type hints of `complete` only: messages may be `user`, `system`, `assistant` with optional `tool_calls: list[ToolCall]`, or `tool` with `tool_call_id`; a tool is `{"name", "description", "parameters"}`), `tests/test_openai_provider.py`.

- [ ] **Step 1: Failing tests** (extend the file's `complete` helper with `tools=None`):

```python
TOOLS = [{"name": "save_note", "description": "Save a note", "parameters": {"type": "object"}},
         {"name": "recall", "description": "Recall", "parameters": {"type": "object"}}]
CALLS = [ToolCall("c1", "save_note", '{"content": "x"}'), ToolCall("c2", "recall", "{}")]
CONVERSATION = [{"role": "system", "content": "S"}, {"role": "user", "content": "Q"},
                {"role": "assistant", "content": "One moment", "tool_calls": CALLS},
                {"role": "tool", "tool_call_id": "c1", "content": "ok"},
                {"role": "tool", "tool_call_id": "c2", "content": "[]"}]

def test_tools_offered():
    _, client = complete(tools=TOOLS)
    assert client.calls[0]["tools"] == [{"type": "function", "strict": False, **t} for t in TOOLS]

@pytest.mark.parametrize("tools", [None, []])
def test_no_tools_offered(tools):
    _, client = complete(tools=tools)
    assert "tools" not in client.calls[0]

def test_calls_and_outcomes_in_the_input():
    _, client = complete(messages=CONVERSATION)
    assert client.calls[0]["input"] == [
        {"role": "user", "content": "Q"},
        {"role": "assistant", "content": "One moment"},
        {"type": "function_call", "call_id": "c1", "name": "save_note", "arguments": '{"content": "x"}'},
        {"type": "function_call", "call_id": "c2", "name": "recall", "arguments": "{}"},
        {"type": "function_call_output", "call_id": "c1", "output": "ok"},
        {"type": "function_call_output", "call_id": "c2", "output": "[]"},
    ]
```

  plus: an assistant message with calls and content `""` or `"  "` gives no text item; a response with two `function_call` items and status `completed` gives both `ToolCall`s in order and `finish_reason == "tool_calls"`; the same with `status="incomplete"` and reason `max_output_tokens` gives `length`, with `content_filter` gives `content_filter`, with status `failed` gives `other`, always keeping the calls.

- [ ] **Step 2:** run the file → FAIL. If an existing test pins `tool_calls` for an incomplete answer, change it: the spec changed.
- [ ] **Step 3: Implement.** The vendor's `input` order follows the messages.
- [ ] **Step 4:** file, then whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.3 02-tools-approval: send tools, calls and outcomes to OpenAI`.

### Task 4: [iris-aex.5.4] Anthropic provider with tools

**Files:** Modify `iris/providers/anthropic_provider.py`, `tests/test_anthropic_provider.py`.

**Consumes:** the message and tool format documented in `iris/harness/gateway.py` (Task 3).

- [ ] **Step 1: Failing tests**, with the same `TOOLS`, `CALLS`, `CONVERSATION` as Task 3:

```python
def test_tools_offered():
    _, client = complete(tools=TOOLS)
    assert client.calls[0]["tools"] == [
        {"name": t["name"], "description": t["description"], "input_schema": t["parameters"]} for t in TOOLS]
    assert "tool_choice" not in client.calls[0]

def test_calls_and_outcomes_in_the_messages():
    _, client = complete(messages=CONVERSATION)
    assert client.calls[0]["messages"] == [
        {"role": "user", "content": "Q"},
        {"role": "assistant", "content": [
            {"type": "text", "text": "One moment"},
            {"type": "tool_use", "id": "c1", "name": "save_note", "input": {"content": "x"}},
            {"type": "tool_use", "id": "c2", "name": "recall", "input": {}}]},
        {"role": "user", "content": [
            {"type": "tool_result", "tool_use_id": "c1", "content": "ok"},
            {"type": "tool_result", "tool_use_id": "c2", "content": "[]"}]},
    ]

def test_second_request_declares_only_the_called_names():
    _, client = complete(messages=CONVERSATION)
    request = client.calls[0]
    assert [t["name"] for t in request["tools"]] == ["save_note", "recall"]
    assert all(t["input_schema"] == {"type": "object"} for t in request["tools"])
    assert request["tool_choice"] == {"type": "none"}
```

  plus: no `tools` and no `tool_choice` for a conversation without calls and `tools` `None` or `[]`; a name called twice is declared once; calls with blank assistant text give no text block; arguments `"{"`, `"[1]"` or `""` become `input == {}`; with calls in the conversation and `tools=TOOLS`, the offered tools are sent and `tool_choice` is absent; a `tool_use` answer with `stop_reason="max_tokens"` gives `length` and keeps the call.

- [ ] **Step 2:** run the file → FAIL.
- [ ] **Step 3: Implement.** Consecutive `tool` messages become one user message.
- [ ] **Step 4:** file, then whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.4 02-tools-approval: send tools, calls and outcomes to Claude`.

### Task 5: [iris-aex.5.5] Outbox and simulated pages

**Files:** Create `iris/mock_backend/search.py`, `tests/test_search.py`. Modify `iris/schemas/domain.py`, `iris/mock_backend/store.py`, `tests/test_store.py`, `tests/examples.py` (a valid `Message`).

**Interfaces — Produces:**
- `domain.Message(Schema)`: `id: Text`, `name: Text`, `channel` (same `Literal` as `Contact`), `address: Text`, `text: Text`.
- `Store.add_message(contact_id: str, text: str) -> Message`, `Store.list_messages() -> list[Message]`; key `messages` in `snapshot()`. Ids `message-<n>` from 1. `NotFoundError` for an unknown contact.
- `search.search(query: str) -> list[dict[str, str]]`: dicts with `title`, `url`, `text`.

- [ ] **Step 1: Failing tests.** Store: new store → `list_messages() == []` and `snapshot()["messages"] == []`; `add_message("contact-1", "Arrivo alle 8")` → id `message-1`, name `Marta Rossi`, channel `telegram`, address `@marta_rossi`, text unchanged; two messages listed in order; after `reset()` empty and the next id is `message-1`; unknown contact → `NotFoundError`, blank text → `ValueError`, both leave `snapshot()` unchanged and the next id `message-1`; returned lists are copies; adding a message does not advance the clock (next note's `created_at` is 09:01 UTC). Update `test_snapshot`'s key set. Search: `search("RISOTTO")` returns a page whose title contains `Risotto` and whose `url` starts with `https://example.com/`; two calls give equal results; `search("zzzz")` and `search("di")` (no word of 3 letters) give `[]`; a query matching two pages ranks the one with more matching words first; changing a returned dict does not change the next result.
- [ ] **Step 2:** run `tests/test_store.py tests/test_search.py` → FAIL.
- [ ] **Step 3: Implement.** Four fictitious pages with Italian and English keywords: a risotto recipe, the Milan–Rome train timetable, the opening hours of a city library, how to repot a plant. Words: `re.findall(r"\w{3,}", query.casefold())`, matched as substrings of title, text and keywords; ties in declared order; keywords are not returned.
- [ ] **Step 4:** files, then whole suite → PASS; `.venv/bin/python -m iris.mock_backend` still prints `Identical results: True`.
- [ ] **Step 5:** commit `iris-aex.5.5 02-tools-approval: add the outbox and the simulated pages`.

### Task 6: [iris-aex.5.6] Tool schemas and registry

**Files:** Create `iris/schemas/tools.py`, `iris/tools/__init__.py` (empty for now), `iris/tools/registry.py`, `tests/test_registry.py`. Modify `pyproject.toml`, `requirements.txt`, `README.md` (the two dependency sentences), `CLAUDE.md` (dependency rule, citing ADR-0005: tool arguments).

**Interfaces — Consumes:** `describe`, `duplicate_keys`, `validation_problems` (Task 2), `text_problem` (Task 1).
**Produces:**
- `schemas.tools`: `RiskLevel(Enum)` with values `read_only`, `side_effect`, `critical`; frozen dataclasses `ToolSpec(name: str, description: str, parameters: dict, risk: RiskLevel)` and `ToolResult(call_id: str, content: str, error: str | None = None)`; `ToolError(ValueError)` built as `ToolError(*problems: str)` with attribute `problems: tuple[str, ...]`, for a tool to report several problems.
- `ToolRegistry`: `register`, `specs`, `execute` (contract), `check(call) -> ToolResult | None`, `preview(call) -> str`, `risk(name: str) -> RiskLevel | None`.

- [ ] **Step 1:** add the dependency and run `.venv/bin/pip install -q -e '.[dev]'`.
- [ ] **Step 2: Failing tests.** With an `echo` read-only tool (`text` mandatory string `minLength: 1`, `channel` optional enum `email|telegram|phone`, `tags` optional array of strings, `additionalProperties: False`) whose function records its calls:

| Arguments | `execute` error contains |
|---|---|
| `""`, `{`, `{"text": NaN}` | `not valid JSON` |
| `[1]`, `null` | `must be a JSON object` |
| `{}` | `text: missing` |
| `{"text": "a", "zz": 1, "yy": 2}` | `zz: unknown field` and `yy: unknown field` |
| `{"text": 5}` | `text: must be a string` |
| `{"text": "a", "channel": "fax"}` | `channel: must be one of`, `email`; not `fax` |
| `{"text": "a", "text": "b"}` | `duplicate key: text` |
| `{"text": "a\u202e"}`, `{"text": "a", "tags": ["\u200b"]}` (escaped in the JSON) | `text: holds the invisible character U+202E`; `tags.0: ... U+200B` |
| `{"text": "  "}` | `text: no visible character` |

  Each gives `content == ""`, `call_id` of the call, and the function never ran; `check` returns the same result. Also: deeply nested JSON (`"[" * 100000`) gives an error; unknown tool → error naming it and `echo`; a valid call → `ToolResult("c1", <text>, None)`, `check` is `None`; a function raising `RuntimeError("a\nb")` → error `a b`; raising an exception without message → its class name; raising `ToolError("several", "x", "y")` → `several; x; y`; raising a pydantic `ValidationError` → error naming the field, without the received value; returning a non-string → an error.
  `register` refuses with `ValueError`, leaving `specs()` as it was: blank name, blank description, name taken, `risk="critical"` (not a `RiskLevel`), `parameters={"type": "objekt"}`, `parameters={"type": "string"}`, function not callable, critical function without a callable `preview`. `specs()` keeps order and returns a new list; `risk("nope") is None`. Critical tool: `check` returns the error when `preview` raises and does not run the function; `preview(call)` returns its text.
- [ ] **Step 3:** run → FAIL. **Step 4: Implement** per design (*Argument errors are our own sentences*); `Draft202012Validator`; problems in order: duplicates, schema, text. Any string in the arguments, at any depth, goes through `text_problem`. `execute` catches `Exception`, not `BaseException`.
- [ ] **Step 5:** file, then whole suite → PASS. **Step 6:** commit `iris-aex.5.6 02-tools-approval: add the tool registry with checked arguments`.

### Task 7: [iris-aex.5.7] The five tools

**Files:** Create `iris/tools/recall.py`, `search_web.py`, `save_note.py`, `set_reminder.py`, `send_message.py`, `tests/test_tools.py`. Modify `iris/tools/__init__.py`.

**Consumes:** Tasks 1, 5, 6. **Produces:** `iris.tools.build_registry(store: Store) -> ToolRegistry`, tools in the order `recall, search_web, save_note, set_reminder, send_message`; each module has `SPEC: ToolSpec` and `make(store: Store) -> Callable`.

Arguments (all `additionalProperties: False`, texts `minLength: 1`, each property with a description): `recall(query)`; `search_web(query)`; `save_note(content, tags?)`; `set_reminder(text, due_at)`; `send_message(to, text, channel?)`.

Outcome content (JSON, `ensure_ascii=False`): `recall` `[]`; `search_web` `{"simulated": true, "results": [...]}`; `save_note` and `set_reminder` the stored element; `send_message` `{"simulated": true, "sent": {...message...}}`.

Descriptions tell the model: `recall` has no memory yet and always returns nothing; `search_web` searches a small simulated index and its results are not real; `set_reminder` needs a date and time with UTC offset, worked out from the current date, and if the person gave no time it must ask instead of calling; `send_message` sends to one contact by name, `channel` only to choose between several entries of the same person, a person approves before sending.

- [ ] **Step 1: Failing tests**, through `build_registry(store).execute(ToolCall(...))`:
  - risk of each tool as in the spec; for each with valid arguments compare `snapshot()` before and after: `recall`, `search_web` nothing; `save_note` only `notes`; `set_reminder` only `reminders`; `send_message` only `messages`.
  - `recall` with query `Marta` (which matches a note) → content `[]`, no error. `search_web` `risotto` → `simulated` true and one title with `Risotto`; `zzzz` → `results == []`.
  - `save_note` without tags → stored `tags == []`, content has `note-3`. `set_reminder` `2026-12-18T10:00:00+01:00` → `reminder-4`, not done, that instant; `domani` and `2026-12-18T10:00:00` → error starting with `due_at: `, store unchanged.
  - `send_message`: `marta` → `message-1` for Marta Rossi; with contacts added through the store: `Marta Rossini` + `to: "marta rossi"` → Marta Rossi; `Marta Bianchi` (email) + `to: "Marta"` → error containing `Marta Rossi (telegram)` and `Marta Bianchi (email)`, no message; second `Marta Rossi` on email + `channel: "email"` → the email one, without channel → error; `Paolo` → error naming `Paolo`; `channel: "phone"` for Marta → error. `check` gives the same errors without effects.
  - `preview`: equals `send_message to Marta Rossi, telegram, @marta_rossi\n| Arrivo alle 8`; a text `a\nApprove? [y/N] y` gives lines `| a` and `| Approve? [y/N] y`; a contact named `Anna\nNeri` shows `Anna Neri` on the first line.
- [ ] **Step 2:** run → FAIL. **Step 3: Implement.** `send_message.make` returns an object with `__call__` and `preview` sharing one `_recipient(to, channel)`; several candidates raise `ToolError("several contacts match '<to>': ask which one", "<name> (<channel>)", ...)`. Exact match compares `casefold()` of stripped names.
- [ ] **Step 4:** file, then whole suite → PASS. **Step 5:** commit `iris-aex.5.7 02-tools-approval: add the five tools`.

### Task 8: [iris-aex.5.8] Approval gate

**Files:** Create `iris/gates/__init__.py`, `iris/gates/approval.py`, `tests/test_approval.py`.

**Produces:** `ApprovalGate(registry: ToolRegistry, ask: Callable[[str], bool] = ask_on_terminal)`, `requires_approval`, `request`; `ask_on_terminal(description: str) -> bool`; `deny_all(description: str) -> bool`.

- [ ] **Step 1: Failing tests.** `requires_approval`: false for the four non-critical tools, true for `send_message` and for an unknown name. `request` passes `registry.preview(call)` to `ask` and returns its answer; when the preview raises, returns `False` without asking. `ask_on_terminal`, with a fake standard input whose `isatty()` is true: `y`, `yes`, `s`, `si`, `sì`, `Sì`, ` YES ` approve; empty line, `n`, `forse`, `sure`, `s s` deny after exactly one line read; end of input denies; `readline` raising `KeyboardInterrupt` denies; `sì` typed as `i` plus combining grave accent approves. The description and `Approve? [y/N] ` are on standard error, nothing on standard output; with the real `send_message` the question holds `Marta Rossi`, `telegram`, `@marta_rossi` and `| Arrivo alle 8`. Not a terminal (a pipe holding `s`), `sys.stdin` closed or `None`: denied, nothing read, standard error holds `approval needs a terminal`. `deny_all` is always false. Standard error not a terminal (standard input is one): denied, nothing read, same line. On a real pseudo-terminal (`pty`): `s\n` typed before the question does not count and the call is denied when the input then closes; `s\n` typed after the question approves; `y` closed by Ctrl-D without Enter denies. `KeyboardInterrupt` while the question is being written denies.
- [ ] **Step 2:** run → FAIL. **Step 3: Implement**; compare the NFC-normalized, stripped, case-folded line.
- [ ] **Step 4:** file, then whole suite → PASS. **Step 5:** commit `iris-aex.5.8 02-tools-approval: add the approval gate`.

### Task 9: [iris-aex.5.9] The single turn

**Files:** Create `iris/harness/tool_turn.py`, `tests/test_tool_turn.py`. Modify `tests/fakes.py` only if needed (`FakeProvider` already records `calls` and `tools_seen` and answers a sequence; an `error` at the second request is needed: allow an exception as an element of `responses`).

**Produces:** `run_turn(provider, messages, registry, gate) -> TurnResult`; frozen dataclasses `TurnResult(answer: str, outcomes: tuple[Outcome, ...])`, `Outcome(call: ToolCall, result: ToolResult)` with property `status` in `done | denied | failed`; `MAX_CALLS = 8`; `DENIED = "DENIED"`.

Order per call: position over `MAX_CALLS` → error `not handled: at most 8 calls per turn`; finish reason `length`, `content_filter` or `other` → error `not handled: the request was incomplete (finish reason <reason>)`; `registry.check`; `gate.requires_approval` and not `gate.request` → `ToolResult(id, "", "DENIED")`; `registry.execute`.

Second request: the caller's messages, then `{"role": "assistant", "content": <first text>, "tool_calls": [...]}`, then one `{"role": "tool", "tool_call_id", "content"}` per call, with `tools=None`. Content: the result as it is; `ERROR: <error>`; `DENIED: the person did not approve; the action was NOT performed`.

- [ ] **Step 1: Failing tests**, with `FakeProvider`, `build_registry(Store())` and a recording `ask`:
  - no calls → the first text, 1 request, no outcomes.
  - `set_reminder` with valid arguments → 2 requests; first offered the five tools as `{"name", "description", "parameters"}` (no risk); second has `tools` `None` and the exact three added parts; store has one new reminder; nobody asked; the caller's list is unchanged.
  - a registered tool that raises → second request holds `ERROR: `, the answer is the second text.
  - message denied → 0 messages, asked once, outcome error `DENIED`, status `denied`, second request holds the `DENIED: ...` text, answer returned; approved → exactly 1 message; two messages → asked twice.
  - ambiguous recipient (add `Marta Bianchi`) → nobody asked, error with both candidates.
  - reminder then denied message → reminder stored, no message, both outcomes in order. 9 reminders → 8 stored, the ninth error, 9 tool messages.
  - for each of `length`, `content_filter`, `other` with two calls, one critical → nothing runs, nobody asked, two errors, 2 requests.
  - second answer with calls → none runs, 2 requests, its text is the answer; second answer `""` or `"\u200d"` → the answer holds `send_message: denied` (one line per call).
  - first message approved, then `ask` denying as after an interruption for the second → 1 message, two outcomes, the turn ends.
  - provider failing at the second request → `ProviderError` propagates, the store keeps the effect.
  - log at INFO on `iris.harness.tool_turn`: `call 1/2: set_reminder done`, `call 2/2: send_message denied`; no record contains the person's name or the text. A name from the model with control characters is logged on one line.
  - source check: over every `iris/**/*.py`, `ast` calls to an attribute named `execute` appear only in `iris/harness/tool_turn.py`.
- [ ] **Step 2:** run → FAIL. **Step 3: Implement.** **Step 4:** file, then whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.9 02-tools-approval: add the single tool turn`.

### Task 10: [iris-aex.5.10] Identity with and without tools

**Files:** Modify `SOUL.md`, `tests/test_identity_files.py`.

- [ ] **Step 1: Failing tests:** the limits section holds `memory` and `past conversations`; `SOUL.md` holds `only through the tools offered in this conversation`, `say so` , `denied`, `failed`, `ask for it`; in lower case it holds none of `you have no tools`, `you take no actions`, `you only answer`. Replace `test_soul_states_current_limits`.
- [ ] **Step 2:** run → FAIL. **Step 3:** replace these parts of `SOUL.md`, the rest unchanged:

```markdown
## Rules

- Reply in Italian unless asked otherwise.
- When you do not know something, say so plainly instead of guessing.
- When a detail you need is missing, such as a time or which person is meant, ask for it.
- Keep answers as short as the question allows.

## Boundaries

- Never invent facts, sources or figures.
- Act only through the tools offered in this conversation. When none is offered, you can only
  answer: say so if you are asked to act.
- Say that something is done only when the outcome of its tool says so. When an action was denied
  or failed, say that it did not happen.
- When an outcome says that it is simulated, say so too.

## What you cannot do yet

- You have no memory of past conversations: each request stands alone.
```

- [ ] **Step 4:** whole suite → PASS. **Step 5:** commit `iris-aex.5.10 02-tools-approval: make the identity hold with and without tools`.

### Task 11: [iris-aex.5.11] `tools_hello`

**Files:** Create `iris/harness/now.py`, `iris/tools_hello.py`, `tests/test_tools_hello.py`. Modify `iris/structured_hello.py`, `README.md`, `CLAUDE.md`.

**Produces:** `now.local_now() -> datetime`, `now.date_line(now: datetime) -> str` (`Current date and time: Thursday 2026-12-17T22:00:00+01:00`); `structured_hello` keeps the module name `_now` and the same prompt; `tools_hello.main(argv=None) -> int`, `tools_hello.build_messages(identity, request, now)`, module names `_now` and `ask_on_terminal` for tests to replace.

Standard error: with `--verbose` `[provider=<p> model=<m> identity=<i>]` first and `[call 1/1: set_reminder done]` per call (a handler attached for the run and removed, as `structured_hello` does); then always, once the turn has started, the effects:

```
[effects, simulated and not kept]
  note note-3: <content>
  reminder reminder-4: <text>, due 2026-12-18T10:00:00+01:00
  message message-1 to Marta Rossi, telegram, @marta_rossi: <text>
```

  each element on one line (`one_line`), or `[no effects]`; then, on failure, `iris: <error>`.

- [ ] **Step 1: Failing tests**, using the `fake_provider` fixture and a replaced `ask_on_terminal`: the scenarios of `specs/cli/spec.md` from *Ask with tools* to *Errors of the command with tools*, one test each, with exact standard output and exit code; `--nega` never calls `ask_on_terminal`; `KeyboardInterrupt` raised by the provider at the second request still prints the sent message among the effects and propagates; the source names no vendor (reuse the check of `test_llm_hello.py::test_entry_point_references_no_vendor`); no option name contains `appro`; `--help` text of `--nega` says it denies; the existing `tests/test_structured_hello.py` passes unchanged.
- [ ] **Step 2:** run → FAIL. **Step 3: Implement**; effects are the elements of the snapshot after the turn that are not in the one before, printed from a `finally`.
- [ ] **Step 4: Documentation.** `README.md`: replace the second introduction paragraph's "At this step" with a past form and add a paragraph for `02-tools-approval`; a usage part for `tools_hello` (options, who may approve, effects, no approval away from a terminal); a requirement map of `spec-02_tools_approval.md` with one row for each of R1–R7 and the ACs, each test name checked to exist. `CLAUDE.md`: the command; `ToolCall` messages and the new fixed contracts in the list of fixed contracts; our own names `check`, `preview`, `risk`, `run_turn`, `TurnResult`; the rules "only `run_turn` calls `registry.execute`" and "critical tools need `preview`".
- [ ] **Step 5:** whole suite → PASS. **Step 6:** commit `iris-aex.5.11 02-tools-approval: add the tools_hello command`.

### Task 12: [iris-aex.5.12] `demo_strumenti`

**Files:** Create `iris/demo_strumenti.py`, `tests/test_demo_strumenti.py`. Modify `README.md`, `CLAUDE.md`.

**Produces:** `main(argv=None) -> int`; argument `approva | lettura | errore | segnaposto | chiedi`, none for the denied message. Own scripted provider in the module, as in `demo_recupero.py`, printing for each request `request 1: tools offered: recall, search_web, save_note, set_reminder, send_message` / `request 2: tools offered: none`, its messages' roles, and every `tool` message's content; then the answer and `messages sent: <n>`. The simulated answer prints the question and `simulated answer: n` (or `y`); `chiedi` uses `ask_on_terminal`.

- [ ] **Step 1: Failing tests:** one per scenario of *Tools demo without a key*, driving `main(argv)` with no credentials and an `iris.config`-free path: default → both `tools offered` lines, `DENIED`, `messages sent: 0`, exit 0; `approva` → `Marta Rossi` in the question, `messages sent: 1`; `lettura` → `simulated`, no `Approve?`; `errore` → `due_at: not an ISO 8601 date and time`; `segnaposto` → a tool content `[]`; `chiedi` with a fake terminal: `s` → 1, empty → 0; an unknown argument → exit 2.
- [ ] **Step 2:** run → FAIL. **Step 3: Implement**, the second scripted answer consistent with the outcome (it never claims a denied message was sent). **Step 4:** document it in `README.md` (with the requirement map) and `CLAUDE.md`; whole suite → PASS.
- [ ] **Step 5:** commit `iris-aex.5.12 02-tools-approval: add the demo_strumenti command`.

### Task 13: [iris-aex.5.13] Live tests

**Files:** Modify `tests/live/test_live.py`, `tests/test_live_collection.py`, `README.md` (the live paragraph).

- [ ] **Step 1:** in `tests/test_live_collection.py` add `test_tool_asked_for` and `test_denied_message` to the names expected per provider → run → FAIL.
- [ ] **Step 2:** add the two live tests, each one subprocess of `iris.tools_hello --verbose`, printing standard error for the run log: `"Ricordami di chiamare Marta il 20 gennaio 2027 alle 10"` → exit 0, `set_reminder done` and `reminder reminder-4` on standard error; `--nega "Scrivi a Marta Rossi che arrivo alle 8"` → exit 0, `send_message denied` and `[no effects]` on standard error, non-empty answer. Do NOT run them.
- [ ] **Step 3:** `.venv/bin/python -m pytest -q tests/test_live_collection.py`, then the whole suite → PASS.
- [ ] **Step 4:** commit `iris-aex.5.13 02-tools-approval: add live tests of the tools`.
