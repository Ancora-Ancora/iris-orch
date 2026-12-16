# Design

## Context

See proposal.md - Why. `iris-app` has the Gateway (`LLMProvider.complete(messages, tools=None) -> LLMResponse`), two Providers that turn system messages into the vendor's own parameter and pass user and assistant messages through, and `iris/llm_hello.py`. Every `LLMResponse` carries real token usage and a finish reason. No Provider retries, and Claude's output is capped at 16000 tokens (`finish_reason="length"` when hit). The course contracts in `materiali/L8-materiali/spec-01_structured_output.md` fix names and signatures of the schemas, `parse`, `parse_with_retry` and `OutputValidationError`.

## Goals / Non-Goals

**Goals:**
- One place (`output_parser`) owns the whole generate, validate, correct loop, on any Provider.
- Store operations that the tools step can call one to one.

**Non-Goals:**
- No change to the Gateway, the Providers, the Canonical response, `llm_hello`, `Settings` or `SOUL.md`.
- No vendor structured-output mode: it would need a Gateway change, which the course spec forbids here.
- `needs_approval` enforces nothing: it is what the model declares. Enforcement belongs to the tools' code (the prompt is not a security boundary).

## Decisions

- **Strict Pydantic base class.** `iris/schemas/domain.py` has `Schema(BaseModel)` with `strict=True, extra="forbid", frozen=True`; every domain class derives from it and has no defaults. Texts are stripped with minimum length 1; `channel` is `Literal["email", "telegram", "phone"]`. `address` is any non-blank text: checking its format belongs to the tool that will send messages. Alternative: Pydantic's default lax mode. Rejected: it turns `"yes"` into `True` silently.
- **Dates parsed with `datetime.fromisoformat`, then required to be aware.** Verified on Pydantic 2.14: strict mode alone accepts the string `"1765000000"` as a date, and a check that runs before validation and returns the string makes strict mode refuse every date, valid ones included. So the before-validator, in JSON mode only, parses the string with the standard library and returns a `datetime`; `AwareDatetime` then refuses a missing offset. Cost: if a later lesson uses dates without offset, they need adapting.
- **Field meanings live in the schema.** `Field(description=...)` says what `actions` (proposed, never done) and `needs_approval` (true if a Proposed action is critical on the product's risk scale) mean, so `schema_instructions` carries them without text of its own per schema.
- **The caller adds the instructions.** `schema_instructions(schema)` returns the text; the caller puts it in its system message. Alternative: `parse_with_retry` adds it. Rejected: it would send content the caller does not see and change the message counts of the course exercise (2, then 4).
- **`parse` errors are one line**, problems joined by `; `, each `<field path>: <message>`, whitespace collapsed (an unknown field name is model text and may hold newlines). The received value is not repeated. Any exception while validating becomes an error: the contract says `parse` never raises.
- **One tolerance.** After stripping, the text may be exactly one fence, bare or labelled `json` in any case. No search for JSON inside prose.
- **Correction messages.** Each failed Attempt appends `assistant` (the raw text) and `user` (the error, plus the request to answer again with the corrected JSON only). With `finish_reason == "length"` the user message also says the answer was truncated and must be shorter. A blank raw text is sent as the placeholder `(empty answer)`, since a vendor may refuse an empty message; the history keeps the raw text. Nothing is appended after the last Attempt.
- **Real tokens, not an estimate.** The course solution speaks of an estimate; every `LLMResponse` already carries the count, so the failure sums it. In the demos the simulated provider supplies the numbers.
- **Log through `logging`**, logger `iris.harness.output_parser`, level INFO, format `attempt 1/2: invalid, tokens in=12 out=5, finish=stop`. Answer and error are left out because they may hold personal data (unknown field names included). `structured_hello --verbose` attaches a standard-error handler to that logger for the run and removes it at the end.
- **Current time in the prompt.** `structured_hello` takes the local time from a module-level function that tests replace, and writes it as ISO 8601 with offset plus the English weekday name (from a fixed list, independent of the locale).
- **Demo provider in the demo module.** `iris/demo_recupero.py` holds its own small scripted provider and the gallery; `tests/fakes.py` is not importable from the package. The gallery: three syntax cases (prose, truncated JSON, a sentence before the JSON), three shape cases (missing field, unknown field, wrong type), four value cases (not a date, date without offset, unknown channel, blank text), two accepted. Command names and arguments stay those of the course; printed text is in English, as everywhere in the repo.
- **The store's clock is part of its state.** It starts at an instant written in `seed.py` and advances one minute per note added, before stamping it; `reset()` restores it with the counters. Alternatives: the caller passes the date (the model would end up choosing it in the tools step), or a replaceable real clock (not deterministic by default).
- **An element is validated before the state moves**, so a refused one consumes neither identifier nor minute.

## Contract

N/A - no dependent repos touched.

## Module design

### iris/harness/output_parser

- **Interface**:
  - `parse(raw: str, schema) -> tuple[object | None, str | None]`: value and `None`, or `None` and a one-line error; never raises.
  - `parse_with_retry(provider, messages, schema, max_attempts=2) -> BaseModel`: `max_attempts` is the total number of requests; below 1 → `ValueError` before any request; leaves `messages` untouched; `OutputValidationError` when the limit is reached; whatever `provider.complete` raises passes through.
  - `schema_instructions(schema) -> str`: text for the system message, derived from the schema; the caller must include it, or the model does not know the shape.
  - `OutputValidationError`: `attempts` (tuple of `Attempt(raw, error, usage, finish_reason)`, in order), `usage` (total `Usage`), `last_error`; its text is one line with the schema name, the number of attempts, the tokens, the last finish reason when it is not `stop` (`tokens in=32 out=12, finish=length`) and the last error, without control characters. It does not hold the raw text.
- **Seam**: the module file; the Provider is passed in, so a test uses a simulated one at the existing Gateway seam. No new adapter.
- **Rejected**: a `StructuredOutput(provider, schema, max_attempts)` object that adds the instructions itself: a second way to do what the fixed contract functions do; a callback per attempt: no caller needs it, the log covers it.
- **Callers**: `structured_hello`, `demo_recupero`; the tools step (validating tool arguments and answers) and later steps.

### iris/mock_backend/store

- **Interface**: `Store()` starts in the initial state.
  - `add_note(content, tags) -> Note`, `list_notes()`, `search_notes(query)`
  - `add_reminder(text, due_at) -> Reminder`, `list_reminders()`, `complete_reminder(reminder_id) -> Reminder`
  - `add_contact(name, channel, address) -> Contact`, `list_contacts()`, `find_contacts(name)`
  - `reset()`, `snapshot() -> dict` (JSON-compatible: `notes`, `reminders`, `contacts`, in listing order)
  - Invariants: the store assigns identifiers and creation dates; listings have a declared order; everything returned is a copy. Errors: invalid element or blank search → `ValueError` (Pydantic's validation error is one); unknown reminder → `NotFoundError(LookupError)` naming the identifier. A failed operation changes nothing.
- **Seam**: `iris/mock_backend/store.py`; one implementation, no abstract interface until a real archive exists. The initial state is data in `seed.py`.
- **Rejected**: generic operations (`add("reminder", {...})`): untyped parameters, errors only at run time; one collection per kind (`store.reminders.add`): one more level, and the operations differ per kind anyway.
- **Callers**: the tools step, one tool per method; the determinism check.

## Risks / Trade-offs

- [Strict rules make a real model fail more often] → errors list every problem at once, the schema states each rule, and the limit is adjustable; the live runs will show whether 2 attempts suffice.
- [The whole history is sent again at each Attempt] → limits are low; tokens are reported.
- [A model that ignores the date line gets the year wrong in `message`] → not detectable by validation; visible in the live run.
- [A later course step may expect other method names on the store] → the contract fixes only the files and their purpose; renaming stays inside one package.
- [Notes carry the store's fictitious date] → accepted: nothing is kept between sessions.
