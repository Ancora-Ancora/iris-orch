# Tasks

## 1. app: validated output

- [x] 1.1 [app] Add `pydantic>=2.12,<3` to `pyproject.toml` and `requirements.txt`, allow it in the dependency rule of `CLAUDE.md` and in `README.md` (ADR-0004, orchestrator), and add `iris/schemas/domain.py`: strict base class `Schema`, `Note`, `Reminder`, `Contact`, `AgentResponse` with described fields, no defaults, ISO 8601 dates with offset; verify with `pip install -e '.[dev]'` and unit tests in `tests/test_domain.py` validating JSON for each shape
  Covers: Domain shapes / Channels of a contact
  Covers: No field left unset / Missing field (AC6)
  Covers: No field left unset / Null or blank value (AC6)
  Covers: No field left unset / Explicit empty list
  Covers: Dates carry their offset / Date with offset
  Covers: Dates carry their offset / Date without offset
  Covers: Dates carry their offset / Value that is not a date
- [x] 1.2 [app] Add `iris/harness/output_parser.py` with `parse(raw, schema)` (one-line error listing every problem, single Markdown fence tolerated, never raises) and `schema_instructions(schema)`; verify with unit tests in `tests/test_output_parser.py`
  Depends on: 1.1
  Covers: Domain shapes / Conforming output becomes data (AC1)
  Covers: Strict conversion / Unknown field
  Covers: Strict conversion / Wrong type is not converted
  Covers: Strict conversion / All problems in one error
  Covers: Malformed output is a recoverable error / Malformed text does not raise (AC2)
  Covers: Markdown code block tolerated / JSON in a code block
  Covers: Markdown code block tolerated / Sentence around the JSON
  Covers: Shape stated to the model / Instructions follow the shape
- [x] 1.3 [app] Add `parse_with_retry(provider, messages, schema, max_attempts=2)`, `Attempt` and `OutputValidationError` (history, token total, one-line text) to `iris/harness/output_parser.py`, with one INFO log line per attempt, and let `tests/fakes.py` `FakeProvider` answer a sequence of responses; verify with unit tests in `tests/test_parse_with_retry.py`
  Depends on: 1.2
  Covers: Correction with the error in context / Corrected at the second attempt (AC3)
  Covers: Correction with the error in context / Conforming at the first attempt
  Covers: Correction with the error in context / Earlier errors stay in context
  Covers: Correction with the error in context / Truncated answer
  Covers: Correction with the error in context / Empty answer
  Covers: Limit on attempts / Limit reached (AC4)
  Covers: Limit on attempts / Default limit
  Covers: Limit on attempts / Invalid limit
  Covers: History of a failure / History after the last attempt
  Covers: Provider failures are not retried / Provider failure during an attempt
  Covers: One log line per attempt / Log without the answer
- [x] 1.4 [app] Add `iris/demo_recupero.py` (default, `esempi`, `esaurito`) with its scripted provider and the gallery of twelve outputs, and document it in `README.md`; verify with unit tests in `tests/test_demo_recupero.py` driving `main(argv)` without credentials
  Depends on: 1.3
  Covers: Recovery demo without a key / Default demo
  Covers: Recovery demo without a key / Gallery of outputs
  Covers: Recovery demo without a key / Exhausted attempts

## 2. app: mock store

- [x] 2.1 [app] Add `iris/mock_backend/seed.py` (initial notes, reminders, contacts and clock start, all written by hand) and `iris/mock_backend/store.py` with `Store` and `NotFoundError` per the design's interface; verify with unit tests in `tests/test_store.py`, including exact identifiers and dates of the initial state and a sequence compared before and after `reset()`
  Depends on: 1.1
  Covers: Known initial state / Initial content
  Covers: Known initial state / Reset
  Covers: Same operations, same results / Repeated sequence (AC5)
  Covers: Same operations, same results / Real clock not used
  Covers: Adding elements / Identifier assigned by the store
  Covers: Adding elements / New reminder is not done
  Covers: Adding elements / Invalid element refused
  Covers: Listing in a declared order / Reminders by due date
  Covers: Listing in a declared order / Ties
  Covers: Searching notes and contacts / Note found by content or tag
  Covers: Searching notes and contacts / Contact found by name
  Covers: Searching notes and contacts / Nothing found
  Covers: Searching notes and contacts / Blank search
  Covers: Completing a reminder / Reminder completed
  Covers: Completing a reminder / Unknown reminder
  Covers: Stored data protected / Returned value changed
  Covers: Snapshot / Snapshot compared
  Covers: Local only / Separate stores
- [x] 2.2 [app] Add `iris/mock_backend/__main__.py` running a known sequence twice with a reset in between and printing the content and `Identical results: True`, and document it in `README.md`; verify with a unit test in `tests/test_mock_backend_main.py`
  Depends on: 2.1
  Covers: Determinism check without a key / Determinism shown

## 3. app: structured command

- [x] 3.1 [app] Add `iris/structured_hello.py` (`--model`, `--identity`, `--max-attempts`, `--verbose`; system message with identity, shape instructions and current local time; validated JSON on stdout; one `iris: ` line and exit 1 on failure), naming no vendor, and complete `README.md` (step description, usage, requirement map of `spec-01_structured_output.md`) and the commands in `CLAUDE.md`; verify with unit tests in `tests/test_structured_hello.py` driving `main(argv)` with a simulated provider
  Depends on: 1.3
  Covers: Ask for a structured answer / Structured answer printed
  Covers: Ask for a structured answer / Corrected answer printed
  Covers: Context of a structured question / System message content
  Covers: Options of the structured command / Attempts limit from the command line
  Covers: Options of the structured command / Invalid attempts limit
  Covers: Options of the structured command / Verbose structured command
  Covers: Options of the structured command / Quiet by default
  Covers: Failure of the structured command / Attempts exhausted
  Covers: Failure of the structured command / Configuration or provider error
- [x] 3.2 [app] Add two live tests per provider to `tests/live/test_live.py`: a normal `structured_hello` request, and a forced correction whose first answer is a supplied malformed one and whose second comes from the real model; verify with `tests/test_live_collection.py` that both are collected per provider with `-m live` and not by default, without running them
  Depends on: 3.1
  Covers: Live runs of the correction / Live runs stay out of the tests

## Workflow follow-up

- Running the two live tests needs credentials and a request from the user; it is tracked like `iris-aex.1.26` and does not block the archive. Each run is recorded in `iris-app/docs/live-runs.md`.
