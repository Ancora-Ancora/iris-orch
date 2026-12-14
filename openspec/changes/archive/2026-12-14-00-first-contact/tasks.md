# Tasks

## 1. app: package scaffolding

- [x] 1.1 [app] Create `pyproject.toml` (Python >=3.12, `openai>=3.68,<4`, extra `dev` with `pytest>=8`, pytest marker `live` excluded by default via `addopts`), `requirements.txt`, `.gitignore` (`.env`, `.venv/`, caches), `.env.example` with placeholder values only, and the empty packages `iris/`, `iris/harness/`, `iris/schemas/`, `iris/providers/`, `tests/`; verify with `pip install -e '.[dev]'` and a test asserting `.env` is git-ignored and `.env.example` holds no real key
  Covers: Credentials never in the repository / .env is ignored and the example has no real key (AC6)

## 2. app: schemas and gateway

- [x] 2.1 [app] Add `iris/schemas/llm.py` with frozen dataclasses `LLMResponse`, `ToolCall`, `Usage` and the `FINISH_REASONS` vocabulary, exactly as the course contract declares; verify with unit tests on positional construction in contract order with no defaults (ADR-0002) and immutability
  Depends on: 1.1
- [x] 2.2 [app] Add `iris/config.py`: `Settings`, hand-parsed `.env`, precedence CLI > environment > `.env` > default, defaults (`gpt-6-luna`, `SOUL.md`, `openai`), identity path resolution (explicit vs. project-root default), `ConfigError` on a missing key; verify with unit tests using a temporary directory and an injected environment
  Depends on: 1.1
  Covers: Settings outside the code / Defaults apply when unset
  Covers: Precedence of settings / Environment wins over .env
  Covers: Precedence of settings / Command line wins over environment
  Covers: Precedence of settings / Empty environment value counts as unset
  Covers: .env format / Comments, blanks and quotes
  Covers: .env format / No .env file
  Covers: Identity resolution / Default identity from another directory
  Covers: Identity resolution / Explicit relative identity
- [x] 2.3 [app] Add `iris/harness/gateway.py`: abstract `LLMProvider.complete(messages, tools=None) -> LLMResponse`, `ProviderError`, the provider registry with lazy import, `register_provider`, `create_provider(settings)`; add `tests/fakes.py` with a `FakeProvider` recording the messages it receives; verify with unit tests (default resolves to the OpenAI provider path, unknown name lists known ones, importing the gateway does not import `openai`)
  Depends on: 2.1, 2.2
  Covers: Provider selection by configuration / Default provider
  Covers: Provider selection by configuration / Unknown provider
- [x] 2.4 [app] Add `iris/providers/openai_provider.py`: Responses API call (system messages → `instructions`, others → `input`, `store=False`, configured model, `max_retries=0`), normalization to the Canonical response per the design table, vendor errors as `ProviderError`; verify with unit tests on an injected fake client
  Depends on: 2.3
  Covers: OpenAI provider / System messages become instructions
  Covers: OpenAI provider / Configured model is used
  Covers: Canonical response / Normalized response exposes content, usage and finish reason (AC3)
  Covers: Canonical response / No tool calls in this step
  Covers: Common finish-reason vocabulary / Truncated answer maps to length
  Covers: Common finish-reason vocabulary / Filtered answer maps to content_filter
  Covers: Common finish-reason vocabulary / Unrecognized vendor status maps to other
  Covers: One request, one answer / Vendor error is not retried

## 3. app: identity

- [x] 3.1 [app] Add `iris/harness/prompt_loader.py` with `load_system_prompt(identity_path)`: UTF-8, read on every call, stripped, `FileNotFoundError` / `ValueError` naming the file; verify with unit tests (edit between two calls returns the new text, missing and empty files fail)
  Depends on: 1.1
  Covers: Missing or empty identity is an error / Missing identity file
  Covers: Missing or empty identity is an error / Empty identity file
- [x] 3.2 [app] Write `SOUL.md` (personal mode, English, "Reply in Italian unless asked otherwise", sections who it is, Tone, Rules, Boundaries, What you cannot do yet) and the fixtures `tests/fixtures/identity_a.md` (marker `PERSONALE`) and `identity_b.md` (marker `UFFICIO`); verify with a test checking the sections and the Italian rule in `SOUL.md` and each fixture's marker instruction
  Depends on: 1.1
  Covers: Personal-mode identity / SOUL.md declares its current limits

## 4. app: entry point

- [x] 4.1 [app] Add `iris/llm_hello.py`: argparse (`question`, `--model`, `--identity`, `--verbose`), settings, system prompt, one `complete` call through `create_provider`, content on stdout, verbose line on stderr, errors as one `iris: <message>` line with exit 1, usage errors exit 2; verify with unit tests driving `main(argv)` with a registered `FakeProvider`, and an `ast` test that the module imports neither `openai` nor `iris.providers`
  Depends on: 2.3, 3.1, 3.2
  Covers: Ask one question from the command line / Answer printed (AC1)
  Covers: Command-line options / Verbose line
  Covers: Command-line options / Model override
  Covers: Command-line options / Identity override
  Covers: Non-stop finish is not an error / Truncated answer
  Covers: Errors without stack traces / Missing question
  Covers: Errors without stack traces / Provider failure
  Covers: Common provider interface / A second provider needs no change to the caller (AC2)
  Covers: Common provider interface / The entry point references no vendor (AC2)
  Covers: Identity loaded from a versioned file / Identity content is in the system prompt (AC4)
  Covers: Identity loaded from a versioned file / Edited identity is picked up on the next conversation
  Covers: Observable effect of the identity / Two identities, two markers (AC5)
  Covers: Settings outside the code / Project starts from configuration (AC6)
  Covers: Missing API key / No key anywhere

## 5. app: live runs and documentation

- [x] 5.1 [app] Add `tests/live/test_live.py` (`@pytest.mark.live`, skipped without `OPENAI_API_KEY`): AC1 answer through `python -m iris.llm_hello`, AC5 same question with `identity_a.md` and `identity_b.md`; add `docs/live-runs.md` with its table header (date UTC, change, model, test, outcome, tokens in/out, notes) and the rule "every run recorded, failures included, never retried to a pass"; verify that `python -m pytest -q` does not collect them and `python -m pytest -m live` runs them (the actual live run and its row belong to `/mra-verify`)
  Depends on: 2.4, 4.1
  Covers: Ask one question from the command line / Live answer (AC1)
  Covers: Observable effect of the identity / Two identities, two markers (AC5)
- [x] 5.2 [app] Write `README.md` (setup, `.env` configuration, usage with the exercise commands, requirement map R1–R6 / AC1–AC6 → files and tests) and `CLAUDE.md` (setup, test, live and run commands, live-run log rule); verify by running every command they list in a fresh venv
  Depends on: 4.1, 5.1

## Workflow follow-up

- Live run of AC1 and AC5 during `/mra-verify`, with its row in `iris-app/docs/live-runs.md`.
- Compare with the reference solution `materiali/L7-materiali/00_first_contact/` only after `/mra-verify` passes, reporting differences.
