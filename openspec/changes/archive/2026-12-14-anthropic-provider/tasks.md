# Tasks

## 1. app: Anthropic provider

- [x] 1.1 [app] Add `anthropic>=2.20,<3` to `pyproject.toml` `dependencies` and to `requirements.txt`; make `tests/conftest.py` clear `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` and `ANTHROPIC_PROFILE` for non-live tests; update the dependency rule and the configuration line of `iris-app/CLAUDE.md` (citing ADR-0003); verify with `pip install -e '.[dev]'` and a `tests/test_conftest.py` test showing those variables are absent in a normal test
- [x] 1.2 [app] In `iris/config.py`, resolve the provider first, then read the selected provider's key (`OPENAI_API_KEY` or `ANTHROPIC_API_KEY`) into `Settings.api_key` and fall back to a per-provider default model (`gpt-6-luna`, `claude-opus-5-5`; unknown providers keep `gpt-6-luna`); `require_api_key` unchanged; verify with unit tests in `tests/test_config.py` (existing ones still green)
  Depends on: 1.1
  Covers: Settings outside the code / Project starts from configuration (AC6)
  Covers: Settings outside the code / Defaults apply when unset
  Covers: Settings outside the code / Claude default model
  Covers: Settings outside the code / Configured model wins over the provider default
  Covers: Missing API key / No key anywhere
- [x] 1.3 [app] Add `iris/providers/anthropic_provider.py` (`AnthropicProvider(settings, client=None)`: client `anthropic.Anthropic(api_key=settings.api_key, max_retries=0)`, one `messages.create` with the configured model, `max_tokens=16000`, system messages joined into `system`, the others as `messages`; normalization and finish mapping per the design table; `anthropic.APIError` → `ProviderError`; the "Could not resolve authentication method" `TypeError` → `ConfigError` naming `ANTHROPIC_API_KEY` and `ant auth login`) and the registry entry `anthropic` in `iris/harness/gateway.py`; verify with unit tests on an injected fake client in `tests/test_anthropic_provider.py`, plus gateway tests (anthropic resolves lazily, unknown name lists `anthropic` and `openai`, importing the gateway imports neither `openai` nor `anthropic`)
  Depends on: 1.2
  Covers: Anthropic provider / System messages become the system prompt
  Covers: Anthropic provider / Configured Claude model is used
  Covers: Anthropic provider / Refusal is returned, not rerouted
  Covers: Anthropic provider / Claude error is not retried
  Covers: Claude answer normalization / Text parts become the content
  Covers: Claude answer normalization / Stop sequence maps to stop
  Covers: Claude answer normalization / Output limit maps to length
  Covers: Claude answer normalization / Refusal maps to content_filter
  Covers: Claude answer normalization / Unknown or missing end maps to other
  Covers: Provider selection by configuration / Default provider
  Covers: Provider selection by configuration / Anthropic provider selected
  Covers: Provider selection by configuration / Unknown provider
  Covers: Claude credentials / Key from .env is used
  Covers: Claude credentials / Sign-in is used when no key is set
- [x] 1.4 [app] Prove the entry point on the Anthropic provider without the network: `IRIS_PROVIDER=anthropic` with the provider's client replaced by a fake prints the answer with exit 0 and sends one request holding the identity and the question; a fake raising the no-credentials `TypeError` gives one `iris:` line naming `ANTHROPIC_API_KEY` and `ant auth login`, exit 1, no stack trace; verify with tests in `tests/test_llm_hello.py`
  Depends on: 1.3
  Covers: Ask one question from the command line / Answer printed (AC1)
  Covers: Missing API key / No Claude credentials at all

## 2. app: live runs and documentation

- [x] 2.1 [app] Parametrize `tests/live/test_live.py` over `openai` and `anthropic` (subprocess with `IRIS_PROVIDER` set; each provider skipped without credentials: `OPENAI_API_KEY`; `ANTHROPIC_API_KEY` in environment or `.env`, `ANTHROPIC_AUTH_TOKEN` in the environment only, or the `~/.config/anthropic/` directory, existence only); add the Provider column to `docs/live-runs.md`; verify with `tests/test_live_collection.py` (both providers collected under `-m live`, the skip decision tested with an injected environment and home directory)
  Depends on: 1.3
  Covers: Ask one question from the command line / Live answer (AC1)
  Covers: Ask one question from the command line / Live runs per provider
- [x] 2.2 [app] Update `.env.example` (commented `IRIS_MODEL`, `IRIS_PROVIDER=anthropic`, `ANTHROPIC_API_KEY` lines, placeholders only), the README (provider selection, per-provider defaults, Claude credentials with `ANTHROPIC_API_KEY` or `ant auth login` and where to install the `ant` CLI, unsetting `IRIS_MODEL` when switching provider, requirement map row) and the commands block of `iris-app/CLAUDE.md`; verify with `tests/test_repository.py` (example still placeholders only, `IRIS_MODEL` commented)
  Depends on: 1.2, 2.1

## Workflow follow-up

- During `/mra-verify`: run the live tests once on Claude (`.venv/bin/python -m pytest -m live -v`, with `ANTHROPIC_API_KEY` in `.env` or after `ant auth login`), record one row per test in `docs/live-runs.md` (provider, model, outcome, tokens), failures included, never retried; AC1 and AC5 passing on Claude closes the deferred bug `iris-aex.1.26`.
