# Tasks

## 1. app: rules on text and JSON from the model

- [ ] 1.1 [app] Add `iris/schemas/text.py` (refused characters, blank text) and apply it to `Text` in `iris/schemas/domain.py`, with `parse_instant(text)` exposing the existing date rule (closes `iris-mjt`); verify with unit tests in `tests/test_text.py` and `tests/test_domain.py`
  Covers: No field left unset / Missing field (AC6)
  Covers: No field left unset / Null or blank value (AC6)
  Covers: No field left unset / Explicit empty list
  Covers: Invisible characters refused / Character refused
  Covers: Invisible characters refused / Visible text accepted
- [ ] 1.2 [app] Add `iris/harness/problems.py` (`describe`, `one_line`, `duplicate_keys`) and use it in `parse`, with `one_line` still importable from `iris/harness/output_parser.py` (closes `iris-h7e`, `iris-6q6`); verify with unit tests in `tests/test_problems.py` and `tests/test_output_parser.py`
  Depends on: 1.1
  Covers: Strict conversion / Unknown field
  Covers: Strict conversion / Wrong type is not converted
  Covers: Strict conversion / All problems in one error
  Covers: Duplicate keys refused / Key repeated
  Covers: Duplicate keys refused / Key repeated in a nested object
  Covers: Limit on errors / Few problems
  Covers: Limit on errors / Many problems
  Covers: Limit on errors / One very long problem

## 2. app: providers with tools

- [ ] 2.1 [app] In `iris/providers/openai_provider.py` send `tools` and translate assistant messages with `tool_calls` and `tool` messages into `function_call` and `function_call_output` items; report `length`, `content_filter` or `other` for an incomplete answer even when it holds calls; document the `tool` role and the neutral tool format in `iris/harness/gateway.py`; verify with unit tests in `tests/test_openai_provider.py` on the request built for an injected fake client
  Covers: Common provider interface / A second provider needs no change to the caller (AC2)
  Covers: Common provider interface / The entry point references no vendor (AC2)
  Covers: Canonical response / Normalized response exposes content, usage and finish reason (AC3)
  Covers: Canonical response / No tool calls in this step
  Covers: Canonical response / Answer with tool calls
  Covers: Common finish-reason vocabulary / Truncated answer maps to length
  Covers: Common finish-reason vocabulary / Truncated answer with tool calls
  Covers: Common finish-reason vocabulary / Filtered answer maps to content_filter
  Covers: Common finish-reason vocabulary / Unrecognized vendor status maps to other
  Covers: Tools in a request / Tools offered
  Covers: Tools in a request / No tools offered
  Covers: Tool calls and outcomes in a conversation / Outcomes sent to OpenAI
  Covers: Tool calls and outcomes in a conversation / Assistant message without text
- [ ] 2.2 [app] In `iris/providers/anthropic_provider.py` send `tools`, translate calls and outcomes into `tool_use` and grouped `tool_result` blocks, and for a conversation with calls but no Tool offered declare only the names already called with `tool_choice` none; verify with unit tests in `tests/test_anthropic_provider.py` on the request built for an injected fake client
  Covers: Canonical response / Answer with tool calls
  Covers: Common finish-reason vocabulary / Truncated answer with tool calls
  Covers: Claude answer normalization / Text parts become the content
  Covers: Claude answer normalization / Stop sequence maps to stop
  Covers: Claude answer normalization / Output limit maps to length
  Covers: Claude answer normalization / Refusal maps to content_filter
  Covers: Claude answer normalization / Unknown or missing end maps to other
  Covers: Tools in a request / Tools offered
  Covers: Tools in a request / No tools offered
  Covers: Tool calls and outcomes in a conversation / Outcomes sent to Claude
  Covers: Tool calls and outcomes in a conversation / Assistant message without text
  Covers: Claude request after tool calls / Second request of a turn on Claude

## 3. app: registry and tools

- [ ] 3.1 [app] Add the Outbox to `iris/mock_backend/store.py` (`Message` schema, `add_message`, `list_messages`, snapshot, reset) and the simulated pages in `iris/mock_backend/search.py`; verify with unit tests in `tests/test_store.py` and `tests/test_search.py`
  Depends on: 1.1
  Covers: Outbox / Message kept
  Covers: Outbox / Outbox reset
  Covers: Outbox / Invalid message refused
- [ ] 3.2 [app] Add `jsonschema>=4.20,<5` to `pyproject.toml` and `requirements.txt` and to the dependency rule of `CLAUDE.md` and `README.md` (ADR-0005, orchestrator); add `iris/schemas/tools.py` (`RiskLevel`, `ToolSpec`, `ToolResult`) and `iris/tools/registry.py` per the design's interface; verify with `pip install -e '.[dev]'` and unit tests in `tests/test_registry.py`
  Depends on: 1.2
  Covers: Declared tools / Declared tool is listed
  Covers: Declared tools / Incomplete declaration refused
  Covers: Declared tools / Critical tool without a preview refused
  Covers: Arguments checked before running / Invalid arguments
  Covers: Arguments checked before running / Duplicate argument
  Covers: Arguments checked before running / Invisible character in an argument
  Covers: Arguments checked before running / Unknown tool
  Covers: Uniform outcome / Successful outcome
  Covers: Uniform outcome / Tool that fails
- [ ] 3.3 [app] Add the five Tools, one module each in `iris/tools/` with `SPEC` and `make(store)`, and `build_registry(store)` in `iris/tools/__init__.py`; verify with unit tests in `tests/test_tools.py` running each Tool through the registry on a new store
  Depends on: 3.1, 3.2
  Covers: Initial tools / Risk levels match the effects (AC2)
  Covers: Recall is a declared placeholder / Recall returns nothing (AC6)
  Covers: Simulated search / Pages found
  Covers: Simulated search / Nothing found
  Covers: Notes and reminders / Note saved
  Covers: Notes and reminders / Reminder created
  Covers: Notes and reminders / Due date that is not a date
  Covers: Recipient of a message / Message sent
  Covers: Recipient of a message / Ambiguous recipient
  Covers: Recipient of a message / Exact name wins
  Covers: Recipient of a message / Same person on two channels
  Covers: Recipient of a message / Unknown recipient

## 4. app: approval and turn

- [ ] 4.1 [app] Add `iris/gates/approval.py` (`ApprovalGate`, `ask_on_terminal`, `deny_all`) per the design's interface; verify with unit tests in `tests/test_approval.py`, with simulated terminal, pipe, end of input and interruption
  Depends on: 3.3
  Covers: The person sees the real effect / Question for a message
  Covers: The person sees the real effect / Text imitating the question
  Covers: Only an explicit yes approves / Answers that approve
  Covers: Only an explicit yes approves / Answers that deny
  Covers: Only an explicit yes approves / Question interrupted
  Covers: Only an explicit yes approves / Answer typed before the question
  Covers: No approval without a terminal / Yes from a pipe
  Covers: No approval without a terminal / Question nobody can see
- [ ] 4.2 [app] Add `iris/harness/tool_turn.py` (`run_turn`, `TurnResult`, `Outcome`, `MAX_CALLS`, one log line per call); verify with unit tests in `tests/test_tool_turn.py` with `FakeProvider` counting requests, questions and messages sent, and a test that no other module of the package calls `registry.execute`
  Depends on: 4.1
  Covers: One turn, no loop / No tool needed
  Covers: One turn, no loop / Tool asked for (AC1)
  Covers: One turn, no loop / Failing tool does not stop the turn (AC5)
  Covers: One turn, no loop / More tools asked for in the second answer
  Covers: One turn, no loop / Second answer without text
  Covers: Several calls in one turn / One denied, one done
  Covers: Several calls in one turn / Too many calls
  Covers: Incomplete answer runs nothing / Truncated request
  Covers: One log line per call / Log without personal data
  Covers: Critical calls need approval / Critical call not approved (AC3)
  Covers: Critical calls need approval / Critical call approved (AC3)
  Covers: Critical calls need approval / Other calls run without asking
  Covers: Critical calls need approval / One approval per call
  Covers: Only calls that can succeed are asked about / Ambiguous recipient not asked about
  Covers: A denial is an outcome / Denial reaches the answer (AC4)

## 5. app: identity and commands

- [ ] 5.1 [app] Rewrite the rules, boundaries and limits of `SOUL.md` so that they hold with and without Tools; verify with unit tests in `tests/test_identity_files.py`
  Covers: Personal-mode identity / SOUL.md declares its current limits
  Covers: Personal-mode identity / SOUL.md holds with and without tools
- [ ] 5.2 [app] Add `iris/harness/now.py` (date line moved from `iris/structured_hello.py`, same output) and `iris/tools_hello.py` (`--model`, `--identity`, `--nega`, `--verbose`, effects on standard error also on failure), naming no vendor, and complete `README.md` (step description, usage, requirement map of `spec-02_tools_approval.md`) and the commands and contracts in `CLAUDE.md`; verify with unit tests in `tests/test_tools_hello.py` driving `main(argv)` with a simulated provider
  Depends on: 4.2, 5.1
  Covers: Ask with tools / Reminder asked for
  Covers: Ask with tools / Message denied
  Covers: Context of a request with tools / System message of a request with tools
  Covers: Effects always shown / Effects of a run
  Covers: Effects always shown / Read-only run
  Covers: Effects always shown / Failure after an action
  Covers: Effects always shown / Answer with control characters
  Covers: Options of the command with tools / Deny without asking
  Covers: Options of the command with tools / Verbose command with tools
  Covers: Errors of the command with tools / Missing request
  Covers: Errors of the command with tools / Provider failure at the first request
- [ ] 5.3 [app] Add `iris/demo_strumenti.py` (default, `approva`, `lettura`, `errore`, `segnaposto`, `chiedi`) with its scripted provider, and document it in `README.md` and `CLAUDE.md`; verify with unit tests in `tests/test_demo_strumenti.py` driving `main(argv)` without credentials
  Depends on: 4.2, 5.2
  Covers: Tools demo without a key / Denied message shown
  Covers: Tools demo without a key / Approved message shown
  Covers: Tools demo without a key / Read-only tool shown
  Covers: Tools demo without a key / Error and placeholder shown
  Covers: Tools demo without a key / Question to the person
- [ ] 5.4 [app] Add two live tests per provider to `tests/live/test_live.py`: a request that needs a Tool (its arguments valid, the effect in the store) and a message denied with `--nega` (no message among the effects); verify with `tests/test_live_collection.py` that both are collected per provider with `-m live` and not by default, without running them
  Depends on: 5.2
  Covers: Live runs of the tools / Live tool runs stay out of the tests

## Workflow follow-up

- Attach `iris-h7e`, `iris-6q6` and `iris-mjt` to the epic at `/mra-track`.
- Running the live tests needs credentials and a request from the user; it is tracked like `iris-aex.1.26` and does not block the archive. Each run is recorded in `iris-app/docs/live-runs.md`.
- At archive, name the Outbox in the Purpose of `openspec/specs/mock-store/spec.md`, and the commands with tools in that of `openspec/specs/cli/spec.md`.
