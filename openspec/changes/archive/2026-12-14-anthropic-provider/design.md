# Design

## Context

`iris-app` holds the `iris` package of `00-first-contact` (archived, `main` at `d1e59c7`). The Gateway (`iris/harness/gateway.py`) resolves providers from a registry whose string entries are imported only when selected; the only entry is `openai`. `iris/config.py` reads one key, `OPENAI_API_KEY`, into `Settings.api_key`, and one model default, `gpt-6-luna`, for every provider. The OpenAI provider builds its client in the constructor (injectable `client=`), calls once with `max_retries=0`, and turns vendor errors into `ProviderError`. Live tests (`tests/live/test_live.py`) are skipped without `OPENAI_API_KEY`. See proposal.md - Why for the motivation, ADR-0003 for the decision to add Claude as an additional provider, ADR-0002 for the positional `LLMResponse`.

Verified on `anthropic` 2.20.0: `anthropic.Anthropic()` builds without credentials; the first `messages.create` then raises `TypeError("Could not resolve authentication method. ...")`, which is not an `anthropic.APIError`. The `ant` CLI is not installed on the dev host.

## Goals / Non-Goals

**Goals:**
- The Anthropic provider fits the existing seam: one registry entry and one module, no change to `llm_hello.py` or to the course contracts.
- Settings stay one immutable `Settings`, resolved once, with the selected provider's key and default model.
- Every new behaviour testable without the network through an injected fake client.

**Non-Goals:**
- Streaming, prompt caching, thinking or effort settings, server-side refusal fallback, tools (accepted and ignored, as for OpenAI).
- Detecting an `ant` sign-in from IRIS itself: the vendor library resolves it.
- A configurable output limit.

## Decisions

### Settings: the selected provider's key and default model

`load_settings` resolves the provider first, then reads the key named by a per-provider table (`openai` → `OPENAI_API_KEY`, `anthropic` → `ANTHROPIC_API_KEY`) into `Settings.api_key`, and falls back to a per-provider default model (`DEFAULT_MODELS = {"openai": "gpt-6-luna", "anthropic": "claude-opus-5-5"}`; a provider not in the table, e.g. a test fake, gets `gpt-6-luna` as today). `Settings` keeps its fields; `api_key` now means "the key of the selected provider". `require_api_key` stays OpenAI's (its message names `OPENAI_API_KEY`), used only by the OpenAI provider. Alternative: one field per vendor key on `Settings`, rejected: every new provider would widen `Settings` and callers would have to pick the right field.

### Anthropic provider

`iris/providers/anthropic_provider.py`, class `AnthropicProvider(settings, client=None)`, registered as `"anthropic": "iris.providers.anthropic_provider:AnthropicProvider"`. Without an injected client it builds `anthropic.Anthropic(api_key=settings.api_key, max_retries=0)`: `api_key=None` leaves the credentials to the library's own chain (`ANTHROPIC_API_KEY` in the process environment, `ANTHROPIC_AUTH_TOKEN`, an `ant auth login` profile). The `.env` key reaches the library only through this argument, since `.env` is never copied into the environment.

`complete` sends `messages.create(model=settings.model, max_tokens=16000, messages=[non-system messages], system="\n\n".join(system contents))`, `system` omitted when there is none. `tools` is accepted and ignored in this step. No `thinking`, `output_config` or `fallbacks`: the model's own defaults apply.

Errors: `anthropic.APIError` (status, connection and timeout errors) → `ProviderError(str(exc))`. A `TypeError` whose message starts with `Could not resolve authentication method` → `ConfigError` naming `ANTHROPIC_API_KEY` (environment or `.env`) and `ant auth login`; any other `TypeError` propagates. `llm_hello.py` already prints `ConfigError` and `ProviderError` as one line with exit 1. Alternative: check for credentials before the call, rejected: IRIS cannot see an `ant` profile without reading the library's credential store.

### Normalization

| Claude answer | Canonical response |
|---|---|
| content blocks of type `text` | `content`, their texts joined with `""`; other block types (thinking) skipped; no text block → `""` |
| content blocks of type `tool_use` | `tool_calls` (`id`, `name`, `json.dumps(input)`); none in this step |
| `usage.input_tokens`, `usage.output_tokens` | `Usage`; missing → `Usage(0, 0)` |
| `stop_reason` `end_turn`, `stop_sequence` | `stop` |
| `stop_reason` `max_tokens` | `length` |
| `stop_reason` `tool_use` | `tool_calls` |
| `stop_reason` `refusal` | `content_filter` |
| `pause_turn`, `None`, anything else | `other` |

`LLMResponse` is built with all four fields, `tool_calls` explicit (ADR-0002).

### Dependency

`anthropic` joins `openai` in `pyproject.toml` `dependencies` and `requirements.txt`, with a lower bound on the major version verified here (`anthropic>=2.20,<3`). It is imported only by `anthropic_provider.py`; a test asserts that importing the Gateway imports neither vendor library. `iris-app/CLAUDE.md`'s dependency rule names it, citing ADR-0003.

### Test isolation

`tests/conftest.py` also clears `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` and `ANTHROPIC_PROFILE` for non-live tests, so no unit test can pick up a developer's Claude credentials. Provider tests inject a fake client recording the request and returning `SimpleNamespace` answers shaped like the SDK's (`content`, `usage`, `stop_reason`); the no-credentials case injects a client whose `messages.create` raises the verified `TypeError`.

### Live runs per provider

`tests/live/test_live.py` parametrizes AC1 and AC5 over `("openai", "anthropic")`. Each subprocess gets `IRIS_PROVIDER=<provider>` in its environment; the model comes from the developer's configuration or the provider default. A provider is skipped when it has no credentials: `openai` without `OPENAI_API_KEY` (environment or `.env`); `anthropic` without `ANTHROPIC_API_KEY` (environment or `.env`), without `ANTHROPIC_AUTH_TOKEN` (environment only: the library reads it from the process environment, and `.env` is never copied there) and without the `ant` profile directory (`~/.config/anthropic/`, checked for existence only, never read). `docs/live-runs.md` gains a Provider column after Date; the row for `00-first-contact`'s AC1 and AC5 is written by this change's verify.

### Configuration examples and docs

`.env.example`: `IRIS_MODEL` becomes a commented line (an uncommented `gpt-6-luna` would override the Claude default), plus commented `IRIS_PROVIDER=anthropic` and `ANTHROPIC_API_KEY` lines. README: provider selection, per-provider defaults, Claude credentials (`ANTHROPIC_API_KEY` or `ant auth login`, with the CLI's install pointer), and the requirement map row for this change.

## Contract

N/A - no dependent repos touched.

## Risks / Trade-offs

- [The `TypeError` message is the library's, not a typed error] → recognized by its stable prefix, pinned by a test with the verified message; any other `TypeError` still propagates, so a bug is not hidden.
- [A developer's `.env` with `IRIS_MODEL=gpt-6-luna` makes the anthropic live run ask Claude for an OpenAI model] → `.env.example` leaves `IRIS_MODEL` commented; the README says to unset it or pass `--model` when switching provider; the live run's failure would be recorded, not retried.
- [The `ant` profile directory exists but the sign-in has expired] → the live run fails with the one-line credentials error and is recorded; the developer signs in again.
- [Claude may answer AC5 without the marker, or refuse] → a live failure is recorded as such, never retried until it passes.
- [Opus 5.5 thinks by default, so output tokens include reasoning] → 16000 leaves room; a truncated answer shows as `finish=length`.
