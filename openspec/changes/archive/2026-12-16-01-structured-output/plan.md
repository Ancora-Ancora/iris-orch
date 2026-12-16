# 01-structured-output Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS turns the model's text into validated domain data, corrects its own malformed answers within a limit, and has a deterministic mock store for the next step's tools.

**Architecture:** Strict Pydantic classes in `iris/schemas/domain.py`; `iris/harness/output_parser.py` owns the generate, validate, correct loop on any `LLMProvider`; `iris/mock_backend/` is an in-memory store built on the same classes. Three thin commands call them. Gateway and Providers do not change.

**Tech Stack:** Python 3.12+, Pydantic v2, pytest.

**Spec:** `openspec/changes/01-structured-output/proposal.md`, `openspec/changes/01-structured-output/specs/` (`structured-output`, `mock-store`, `cli`), `openspec/changes/01-structured-output/design.md`

## Global Constraints

- Everything written to the repo is in English (Italian only in example questions and in the course's command words `demo_recupero`, `esempi`, `esaurito`).
- Fixed contracts, exact: `parse(raw: str, schema) -> tuple[object | None, str | None]`; `parse_with_retry(provider, messages, schema, max_attempts=2) -> BaseModel`; `OutputValidationError`; fields `Note(id, content, tags, created_at)`, `Reminder(id, text, due_at, done)`, `Contact(id, name, channel, address)`, `AgentResponse(message, actions, needs_approval)`.
- Do not modify `iris/harness/gateway.py`, `iris/providers/`, `iris/schemas/llm.py`, `iris/llm_hello.py`, `iris/config.py`, `SOUL.md`.
- Runtime dependencies: `openai`, `anthropic`, `pydantic>=2.12,<3`. Nothing else.
- Tests never hit the network. Never run the live tests (`-m live`); collecting them is allowed.
- No module outside `iris/providers/` names a vendor.
- Never read `materiali/` (course reference solutions).
- All commands run from the worktree `.worktrees/01-structured-output/app`; its `.venv` exists.

## Review Focus

- A code block with Windows line endings or an uppercase label (`JSON`) → accepted like any other (Task 2).
- Valid JSON in a code block whose text itself contains three backticks → accepted, content intact (Task 2).
- An unknown field name holding a newline → the error is still one line (Task 2).
- The caller changes the `tags` list after passing it to `add_note` → the stored note does not change (Task 5).
- `--verbose` used twice in one process → each run prints each attempt once (Task 7).

---

### Task 1: [iris-aex.4.1] Add pydantic and the strict domain schemas

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.1 01-structured-output: add pydantic and the strict domain schemas`

**Files:**
- Modify: `pyproject.toml`, `requirements.txt` (add `pydantic>=2.12,<3`), `CLAUDE.md` (dependency rule), `README.md` (two places listing the dependencies)
- Create: `iris/schemas/domain.py`, `tests/examples.py`, `tests/test_domain.py`

**Interfaces:**
- Produces: `Schema` (base class), `Note`, `Reminder`, `Contact`, `AgentResponse` in `iris/schemas/domain.py`; `tests/examples.py` with `VALID: dict[type[Schema], dict]`, one JSON-ready dict per class.

- [ ] **Step 1: Write the failing tests** in `tests/test_domain.py`, all through `Model.model_validate_json(json.dumps(data))`

`VALID` values: note `{"id": "note-1", "content": "Buy a plant", "tags": ["gifts"], "created_at": "2026-01-10T09:00:00+01:00"}`; reminder `{"id": "reminder-1", "text": "Call Marta", "due_at": "2026-12-16T10:00:00+01:00", "done": False}`; contact `{"id": "contact-1", "name": "Marta", "channel": "telegram", "address": "@marta"}`; agent response `{"message": "Va bene, è fatta così", "actions": ["create a reminder to call Marta"], "needs_approval": False}`.

Tests (an invalid case asserts `ValidationError` and that the field is in `{e["loc"][0] for e in exc.errors()}`):
- `test_valid_example_is_accepted` (per class): `json.loads(value.model_dump_json())` equals the example for the non-date fields; dates compare equal as `datetime`.
- `test_every_field_is_mandatory` (per class and field): that field removed → error on it.
- `test_null_is_refused` (per class and field): `None` → error on it.
- `test_blank_text_is_refused`: `"   "` for `Note.content`, `Reminder.text`, `Contact.name`, `Contact.address`, `AgentResponse.message`, every `id`, and an element of `tags` and of `actions`.
- `test_empty_lists_are_accepted`: `tags: []`, `actions: []`.
- `test_channels`: `email`, `telegram`, `phone` accepted; `fax` refused, the message naming the three allowed values.
- `test_date_with_offset`: `due_at == datetime(2026, 12, 16, 9, 0, tzinfo=timezone.utc)`; the `Z` suffix is accepted too.
- `test_date_without_offset`: `"2026-12-16T10:00:00"` → error on `due_at` whose message contains `timezone`.
- `test_not_a_date`: `"domani"`, `"1765000000"`, `1765000000`, `""` → error on `due_at`.
- `test_unknown_field_is_refused`, `test_wrong_type_is_not_converted` (`needs_approval: "yes"`, `done: 1`).
- `test_values_are_frozen`: assigning a field raises `ValidationError`.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_domain.py`. Expected: collection error, no module `iris.schemas.domain`.

- [ ] **Step 3: Implement `iris/schemas/domain.py`**

`Schema(BaseModel)` with `model_config = ConfigDict(strict=True, extra="forbid", frozen=True)`. No field has a default. `Text = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1)]`. `channel: Literal["email", "telegram", "phone"]`. The date type must be exactly this (a validator returning the string breaks strict mode):

```python
def _parse_iso(value: object, info: ValidationInfo) -> object:
    """Strict mode alone would also accept a numeric string as a timestamp."""
    if info.mode == "json" and isinstance(value, str):
        try:
            return datetime.fromisoformat(value)
        except ValueError:
            raise ValueError("not an ISO 8601 date and time") from None
    return value


Instant = Annotated[
    AwareDatetime,
    BeforeValidator(_parse_iso),
    Field(description="ISO 8601 date and time with UTC offset, e.g. 2026-01-20T10:00:00+01:00"),
]
```

`AgentResponse` field descriptions: `message` "what to say to the person"; `actions` "actions you propose, one sentence each; proposed, never already done; empty list if none"; `needs_approval` "true if any proposed action is critical, such as sending a message to someone or anything hard to undo".

- [ ] **Step 4: Update the dependency files and docs**

`CLAUDE.md` rule: runtime `openai`, `anthropic` (ADR-0003) and `pydantic` v2 (ADR-0004, domain schemas and output validation); dev `pytest`; no dotenv or agent framework. Add the new fixed contracts of `iris/schemas/domain.py` to its contract list. `README.md`: the dependency sentences name `pydantic`.

- [ ] **Step 5: Verify and commit**

Run: `.venv/bin/pip install -q -e '.[dev]' && .venv/bin/python -m pytest -q`. Expected: all pass. Commit with the message above.

---

### Task 2: [iris-aex.4.2] Add parse and schema_instructions

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.2 01-structured-output: add parse and schema_instructions`

**Files:**
- Create: `iris/harness/output_parser.py`, `tests/test_output_parser.py`

**Interfaces:**
- Consumes: the classes of `iris/schemas/domain.py`; `tests/examples.py` `VALID`.
- Produces: `parse(raw: str, schema) -> tuple[object | None, str | None]`; `schema_instructions(schema) -> str`.

- [ ] **Step 1: Write the failing tests** in `tests/test_output_parser.py`

- `test_conforming_output` (per class): `parse(json.dumps(VALID[cls]), cls)` gives an instance of `cls` and `None`.
- `test_malformed_text_returns_an_error`: `""`, `"   "`, `"Ciao"`, `'{"message": "a'`, `"[1]"`, `"null"`, `"[" * 5000`, `'"\ud800"'` → value is `None`; error is a non-empty `str` without `"\n"`.
- `test_syntax_error_names_the_position`: the error for `'{"message": '` contains `line 1 column`.
- `test_all_problems_in_one_error`: `{"message": "a", "needs_approval": "yes"}` → error contains `actions` and `needs_approval`.
- `test_unknown_field`: error contains its name; with the name `"a\nb"` the error has no newline.
- `test_nested_position`: `actions: ["ok", " "]` → error contains `actions.1`.
- `test_received_value_not_repeated`: `needs_approval: "segreto"` → `segreto` not in the error.
- `test_code_block`: valid JSON in a bare fence, in `json`, in `JSON`, with `\r\n` line endings, with blank lines around the block → accepted.
- `test_backticks_inside_the_json`: a message holding three backticks, inside a fence → accepted, `message` intact.
- `test_text_around_json`: a sentence before the JSON, after it, before a fence, after a fence; two fences one after the other; a fence labelled `python` → error.
- `test_parse_never_raises`: a `Schema` subclass whose validator raises `TypeError("boom")` → `(None, error)`.
- `test_schema_instructions`: for `AgentResponse` contains `message`, `actions`, `needs_approval`, the word `proposed`, and `json.dumps(AgentResponse.model_json_schema(), ensure_ascii=False)`; for `Note` contains `created_at` and not `needs_approval`.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_output_parser.py`. Expected: no module `iris.harness.output_parser`.

- [ ] **Step 3: Implement**

`parse`: strip; if the whole text is one fence (opening line of three backticks with an empty or `json` label, case-insensitive; closing three backticks at the very end), keep its content; `schema.model_validate_json(text)`. On `ValidationError`, join `<loc joined by ".">: <msg>` (only `<msg>` when `loc` is empty) with `"; "`. On any other `Exception`, `"<exception class name>: <text>"`. Collapse all whitespace in the error to single spaces.

`schema_instructions` text:

```
Reply with exactly one JSON object and nothing else: no text before or after it.
It must conform to this JSON Schema. Every field is required, no other field is allowed, and dates are ISO 8601 with UTC offset.
<the JSON Schema on one line>
```

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q`. Expected: all pass. Commit with the message above.

---

### Task 3: [iris-aex.4.3] Add parse_with_retry with history and log

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.3 01-structured-output: add parse_with_retry with history and log`

**Files:**
- Modify: `iris/harness/output_parser.py`, `tests/fakes.py`, `CLAUDE.md` (contract list: `parse`, `parse_with_retry`, `OutputValidationError`)
- Create: `tests/test_parse_with_retry.py`

**Interfaces:**
- Consumes: `parse`; `LLMProvider.complete(messages, tools=None) -> LLMResponse`; `Usage(input_tokens, output_tokens)`.
- Produces:
  - `parse_with_retry(provider, messages, schema, max_attempts=2) -> BaseModel`
  - `Attempt(raw: str, error: str, usage: Usage, finish_reason: str)`, frozen dataclass
  - `OutputValidationError(schema_name: str, attempts: Sequence[Attempt])`, an `Exception` with `attempts: tuple[Attempt, ...]`, `usage: Usage` (sum), `last_error: str`
  - logger name `iris.harness.output_parser`
  - `FakeProvider(responses=[...])`: one response per call, the last one repeated; existing uses unchanged (`response`, `error`, `calls`, `tools_seen`, `settings`).

- [ ] **Step 1: Write the failing tests** in `tests/test_parse_with_retry.py`, with `MESSAGES` = one system and one user message, `GOOD` = the valid `AgentResponse` JSON, `BAD` = `'{"message": "a"}'`

- `test_corrected_at_the_second_attempt`: `[BAD, GOOD]` → an `AgentResponse`; 2 calls; second call has 4 messages, the first two equal to `MESSAGES`, `[2] == {"role": "assistant", "content": BAD}`, `[3]["role"] == "user"` and `parse(BAD, AgentResponse)[1] in [3]["content"]`; `MESSAGES` unchanged and still of length 2.
- `test_conforming_at_first`: 1 call, equal to `MESSAGES`.
- `test_earlier_errors_stay_in_context`: `[BAD, "Ciao", GOOD]`, `max_attempts=3` → third call has 6 messages with `BAD`, its error, `"Ciao"`, its error, in order.
- `test_truncated_answer`: first response with `finish_reason="length"` → the correction contains `truncated` and `shorter`; with `"stop"` it does not contain `truncated`.
- `test_truncated_but_valid_is_accepted`: `GOOD` with `finish_reason="length"` → returned after 1 call.
- `test_empty_answer`: first response `""` → every message content of the second call is non-blank; after exhaustion `attempts[0].raw == ""`.
- `test_limit` for 1, 2, 3 with always `BAD`: exactly that many calls, then `OutputValidationError`; `test_default_limit`: 2 calls.
- `test_invalid_limit` for 0 and -1: `ValueError`, 0 calls.
- `test_history`: usages `(12, 5)` and `(20, 7)` → `attempts` holds both raw texts, errors, usages, finish reasons in order; `usage == Usage(32, 12)`; `last_error == attempts[-1].error`; `str(error)` equals `f"no valid AgentResponse after 2 attempts (tokens in=32 out=12): {error.last_error}"` (with a last finish reason other than `stop`, the parenthesis ends with `, finish=<reason>`); with a limit of 1 it says `1 attempt `.
- `test_provider_failure_passes_through`: `FakeProvider(error=ProviderError("down"))` → the same exception object, 1 call.
- `test_log`: `[BAD containing the unknown field "Marta Rossi", GOOD]` with `caplog` at INFO → messages are exactly `attempt 1/2: invalid, tokens in=12 out=5, finish=stop` and `attempt 2/2: valid, tokens in=12 out=5, finish=stop`.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_parse_with_retry.py`. Expected: import error.

- [ ] **Step 3: Implement**

Work on copies of the messages. Correction text: `Your previous answer is not valid: <error>` + newline + `Reply again with the corrected JSON object only.`; when truncated, append `The answer was truncated: make it shorter.` A blank raw text is sent as `(empty answer)`. Append nothing after the last attempt.

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q`. Expected: all pass. Commit with the message above.

---

### Task 4: [iris-aex.4.4] Add the demo_recupero command

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.4 01-structured-output: add the demo_recupero command`

**Files:**
- Create: `iris/demo_recupero.py`, `tests/test_demo_recupero.py`
- Modify: `README.md` (Usage: the three forms, no key needed)

**Interfaces:**
- Consumes: `parse`, `parse_with_retry`, `OutputValidationError`, `schema_instructions`, `AgentResponse`, `Reminder`, `Contact`.
- Produces: `main(argv: list[str] | None = None) -> int`; `EXAMPLES: tuple[tuple[str, str, type], ...]` (label, raw text, schema).

- [ ] **Step 1: Write the failing tests** in `tests/test_demo_recupero.py`, with `main(argv)` and `capsys`

- `test_default`: returns 0; output contains `request 1: 2 messages (system, user)` and `request 2: 4 messages (system, user, assistant, user)`, the error text, and as last line a JSON object that validates as `AgentResponse`.
- `test_examples`: `EXAMPLES` has 12 entries; `parse` refuses exactly 10; the two accepted are labelled `valid JSON` and `JSON in a code block`; `main(["esempi"])` returns 0 and prints every label, with `accepted` on 2 lines and `refused: ` followed by the error on 10.
- `test_exhausted`: `main(["esaurito"])` returns 0; output contains requests 1 to 3 (2, 4, 6 messages) and the `OutputValidationError` text, `no valid AgentResponse after 3 attempts (tokens in=`.
- `test_unknown_argument`: `main(["altro"])` → `SystemExit` with code 2.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_demo_recupero.py`. Expected: import error.

- [ ] **Step 3: Implement**

A private scripted `LLMProvider` returns fixed responses with fixed usage and prints one `request N: ...` line per call. Gallery, in this order: prose; truncated JSON; a sentence before the JSON; missing field; unknown field; wrong type; not a date; date without offset; unknown channel; blank text; valid JSON; JSON in a code block. Argument: optional positional `mode`, choices `esempi`, `esaurito`.

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q`, then each form of the command by hand. Expected: all pass, output readable. Commit with the message above.

---

### Task 5: [iris-aex.4.5] Add the deterministic mock store and its seed

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.5 01-structured-output: add the deterministic mock store and its seed`

**Files:**
- Create: `iris/mock_backend/__init__.py`, `iris/mock_backend/seed.py`, `iris/mock_backend/store.py`, `tests/test_store.py`
- Modify: `CLAUDE.md` (contract list: `iris/mock_backend/store.py`, `seed.py`)

**Interfaces:**
- Consumes: `Note`, `Reminder`, `Contact`.
- Produces: `seed.CLOCK_START`, `seed.NOTES`, `seed.REMINDERS`, `seed.CONTACTS`; in `store.py`, `NotFoundError(LookupError)` and `Store()` with `add_note(content, tags)`, `list_notes()`, `search_notes(query)`, `add_reminder(text, due_at)`, `list_reminders()`, `complete_reminder(reminder_id)`, `add_contact(name, channel, address)`, `list_contacts()`, `find_contacts(name)`, `reset()`, `snapshot() -> dict`.

Seed (`CLOCK_START` = `2026-01-15T09:00:00+00:00`):

| id | fields |
|---|---|
| note-1 | "Gift ideas for Marta: a book or a plant", tags gifts, marta, 2026-01-10T09:00:00+01:00 |
| note-2 | "Project meeting: agree on the delivery date", tags work, 2026-01-12T15:30:00+01:00 |
| reminder-1 | "Call Marta", 2026-01-20T10:00:00+01:00, not done |
| reminder-2 | "Pay the electricity bill", 2026-01-18T18:00:00+01:00, not done |
| reminder-3 | "Send the report to Luca", 2026-01-12T12:00:00+01:00, done |
| contact-1 | Marta Rossi, telegram, @marta_rossi |
| contact-2 | Luca Bianchi, email, luca.bianchi@example.com |
| contact-3 | Studio Verdi, phone, +39 02 555 0100 |

- [ ] **Step 1: Write the failing tests** in `tests/test_store.py`

- `test_initial_content`: ids and dates exactly as the table, written out in the test, not read from `seed`.
- `test_new_note`: two added notes get `note-3`, `note-4` and `created_at` 09:01 and 09:02 UTC of 2026-01-15; `test_new_reminder`: `reminder-4`, `done is False`; `test_new_contact`: `contact-4`.
- `test_repeated_sequence`: a function running every operation and collecting each result and the final `snapshot()`; run, `reset()`, run → equal.
- `test_reset`: after additions and a completion, `reset()` → `snapshot()` equals `Store().snapshot()`, and the next note equals the first one added to a new store.
- `test_invalid_element_changes_nothing`: blank content, blank tag, naive `due_at`, channel `fax` → `ValueError`; snapshot unchanged; the next valid note is `note-3` at 09:01.
- `test_reminders_by_instant`: `11:00+02:00` comes before `09:30+00:00` of the same day; done ones included.
- `test_ties_keep_insertion_order`: 12 reminders with the same due date come in the order added (so `reminder-10` follows `reminder-9`).
- `test_contacts_by_name`: `alberto` (lowercase) comes before `Luca Bianchi`.
- `test_search_notes`: `"MARTA"` finds note-1 and a new note with tag `marta`; no match → `[]`; `test_find_contacts`: `"ross"` finds contact-1; `test_blank_search`: `"  "` → `ValueError` for both.
- `test_complete_reminder`: returned and listed as done, also the second time; `test_unknown_reminder`: `NotFoundError` with `reminder-99` in its text, snapshot unchanged.
- `test_returned_values_are_copies`: appending to `tags` of a returned note, of a listed note, of the list passed to `add_note`, and changing a snapshot → a new read gives the original.
- `test_snapshot`: equal for two new stores; `json.loads(json.dumps(s)) == s`; keys `notes`, `reminders`, `contacts`.
- `test_stores_are_separate`.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_store.py`. Expected: import error.

- [ ] **Step 3: Implement**

Keep each kind in insertion order and rely on the stable sort (notes by `created_at`, reminders by `due_at`, contacts by `name.casefold()`). Next number = highest of the seed + 1, kept in a counter. Build and validate the element first, then advance counter and clock. Return `model_copy(deep=True)`; the snapshot uses `model_dump(mode="json")`. The module docstring says that the data is fictitious and the clock is not the real one.

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q`. Expected: all pass. Commit with the message above.

---

### Task 6: [iris-aex.4.6] Add the mock_backend determinism check

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.6 01-structured-output: add the mock_backend determinism check`

**Files:**
- Create: `iris/mock_backend/__main__.py`, `tests/test_mock_backend_main.py`
- Modify: `README.md` (Usage: the command, no key needed)

**Interfaces:**
- Consumes: `Store`.
- Produces: `main() -> int`.

- [ ] **Step 1: Write the failing tests** in `tests/test_mock_backend_main.py`

- `test_identical`: `main()` returns 0; the last output line is `Identical results: True`; the output contains `note-3` and `reminder-4`.
- `test_difference_is_reported`: with `Store.reset` monkeypatched to do nothing, `main()` returns 1 and prints `Identical results: False`.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_mock_backend_main.py`. Expected: import error.

- [ ] **Step 3: Implement**

Sequence: add a note, add a reminder, complete `reminder-1`, add a contact, search notes, list reminders. Compare the results of every operation and the final snapshot; print the snapshot as indented JSON (`ensure_ascii=False`).

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q` and `.venv/bin/python -m iris.mock_backend`. Expected: all pass, `Identical results: True`. Commit with the message above.

---

### Task 7: [iris-aex.4.7] Add the structured_hello command

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.7 01-structured-output: add the structured_hello command`

**Files:**
- Create: `iris/structured_hello.py`, `tests/test_structured_hello.py`
- Modify: `README.md` (step description at the top, Usage, requirement map of `spec-01_structured_output.md` R1–R6 / AC1–AC6 with code and tests), `CLAUDE.md` (commands)

**Interfaces:**
- Consumes: `load_settings`, `create_provider`, `load_system_prompt`, `ConfigError`, `ProviderError` as `iris/llm_hello.py` does; `schema_instructions`, `parse_with_retry`, `OutputValidationError`, `AgentResponse`; fixtures `fake_provider`, `registry_snapshot`; `FakeProvider.responses`.
- Produces: `main(argv: list[str] | None = None) -> int`; `build_messages(identity: str, question: str, now: datetime) -> list[dict[str, str]]`; `_now() -> datetime` (local, with offset; tests replace it).

- [ ] **Step 1: Write the failing tests** in `tests/test_structured_hello.py`

- `test_answer_printed`: exit 0; stdout is one line; `json.loads(stdout)` equals the valid example; `è` is in stdout unescaped; stderr empty.
- `test_corrected_answer`: `[BAD, GOOD]` → exit 0, stdout only the good answer.
- `test_messages`: with `_now` = `datetime(2026, 12, 15, 22, 0, tzinfo=timezone(timedelta(hours=1)))` → 2 messages; the system one starts with the content of `SOUL.md`, contains `schema_instructions(AgentResponse)`, `2026-12-15T22:00:00+01:00` and `Tuesday`; the user one is the question; an unquoted question is joined with spaces.
- `test_now_has_an_offset`: `_now().utcoffset() is not None` and `_now().microsecond == 0`.
- `test_max_attempts`: `--max-attempts 3` with always `BAD` → 3 calls; `0`, `-1`, `due` → `SystemExit` 2, 0 calls.
- `test_exhausted`: always `BAD` → exit 1, stdout empty, stderr one line starting `iris: no valid AgentResponse after 2 attempts (tokens in=24 out=10): `.
- `test_verbose`: `--verbose` with `[BAD, GOOD]` → stderr lines exactly `[provider=fake model=gpt-6-luna identity=SOUL.md]`, `[attempt 1/2: invalid, tokens in=12 out=5, finish=stop]`, `[attempt 2/2: valid, tokens in=12 out=5, finish=stop]`; a second run in the same process prints three lines again; afterwards the parser's logger has its original handlers and level.
- `test_overrides`: `--model` and `--identity` reach the settings and the system message.
- `test_errors_are_one_line`: provider error, unknown provider, missing identity → exit 1, stdout empty, one stderr line starting `iris: `.
- `test_references_no_vendor`: as `test_entry_point_references_no_vendor` in `tests/test_llm_hello.py`, on this module.

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_structured_hello.py`. Expected: import error.

- [ ] **Step 3: Implement**

System message: identity, blank line, `schema_instructions(AgentResponse)`, blank line, `Current date and time: <weekday> <ISO 8601 with offset>`. Weekday from a fixed English tuple. The verbose handler writes to `sys.stderr` with format `[%(message)s]` and is removed in a `finally`, with the level restored. Output: `model_dump_json()`.

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q`. Expected: all pass. Commit with the message above.

---

### Task 8: [iris-aex.4.8] Add the structured-output live tests

**Worktree:** `.worktrees/01-structured-output/app` (branch `change/01-structured-output`)
**Commit message:** `iris-aex.4.8 01-structured-output: add the structured-output live tests`

**Files:**
- Modify: `tests/live/test_live.py`, `tests/test_live_collection.py`, `README.md` (Tests section)

**Interfaces:**
- Consumes: `structured_hello.build_messages`, `structured_hello._now`, `parse_with_retry`, `create_provider`, `load_settings`; the `provider` fixture and `_output` of `test_live.py`.

- [ ] **Step 1: Write the failing test**: `tests/test_live_collection.py` expects `test_structured_answer[openai]`, `[anthropic]`, `test_forced_correction[openai]`, `[anthropic]` with `-m live`, and none of them by default.

- [ ] **Step 2: Run it to verify it fails**

Run: `.venv/bin/python -m pytest -q tests/test_live_collection.py`. Expected: 1 failed, names missing.

- [ ] **Step 3: Add the live tests**

- `test_structured_answer(provider)`: subprocess `python -m iris.structured_hello --verbose "Ricordami di chiamare Marta domani alle 10"`; prints stderr; exit 0 and stdout validates as `AgentResponse`.
- `test_forced_correction(provider)`: a wrapper `LLMProvider` whose first `complete` returns `LLMResponse('{"message": "Va bene"}', [], Usage(0, 0), "stop")` and whose later calls go to the real provider, built from `load_settings(environ={**os.environ, "IRIS_PROVIDER": provider}, env_file=PROJECT_ROOT / ".env")`; `parse_with_retry(..., AgentResponse, max_attempts=2)` returns an `AgentResponse` after exactly one real call; prints the model, tokens and finish reason needed by `docs/live-runs.md`.

Do not run them.

- [ ] **Step 4: Verify and commit**

Run: `.venv/bin/python -m pytest -q` (all pass) and `.venv/bin/python -m pytest -m live --collect-only -q` (8 tests collected, none run). Commit with the message above.
