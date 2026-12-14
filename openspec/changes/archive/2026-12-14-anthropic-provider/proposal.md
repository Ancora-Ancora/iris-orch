# Proposal

## Why

IRIS answers only through OpenAI, and we have no OpenAI key: the live runs of `00-first-contact` (AC1, AC5) were never executed and are deferred to this slice (bug `iris-aex.1.26`). Per ADR-0003 we add Claude as an additional **Provider** behind the same **Gateway**, selected by configuration, while OpenAI stays the default and the course reference. It is slice 2 of the roadmap `docs/roadmap/iris.md` (epic `iris-aex.2`), our own slice with no course spec behind it; it also proves AC2 of `materiali/L7-materiali/spec-00_first_contact.md` with a real second provider, and gives AC1 and AC5 their first **Live run**.

## What Changes

- A **Provider** for Anthropic (Claude, Messages API), registered under the name `anthropic` and selected with `IRIS_PROVIDER=anthropic`; it translates conversations and answers to and from the **Canonical response** like the OpenAI one: system messages as the request's system prompt, the answer's text blocks as the content, token usage, and a finish-reason translation (`end_turn`/`stop_sequence` → `stop`, `max_tokens` → `length`, `tool_use` → `tool_calls`, `refusal` → `content_filter`, anything else → `other`). One request, one answer: no retries and no refusal fallback to another model. Output limit fixed at 16000 tokens.
- A model default per provider: `gpt-6-luna` for `openai` (unchanged), `claude-opus-5-5` for `anthropic`; `--model` and `IRIS_MODEL` still win.
- Credentials for Claude: `ANTHROPIC_API_KEY` from the environment or `.env` when set; otherwise the vendor library's own sign-in (an `ant auth login` profile or `ANTHROPIC_AUTH_TOKEN` in the environment); with none, a one-line error naming both ways, before any answer.
- Live runs parametrized by provider: each provider's AC1 and AC5 runs are skipped when it has no credentials; `docs/live-runs.md` gains a Provider column.
- `anthropic` becomes a runtime dependency next to `openai`, imported only when its provider is selected. `.env.example` and the README document the new settings and the sign-in.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `llm-gateway`: adds the Anthropic Provider requirement and its finish-reason and content translation; the provider list in the unknown-provider error grows to include `anthropic`.
- `configuration`: the model default becomes per provider; `ANTHROPIC_API_KEY` joins the settings; the missing-credentials requirement covers the Anthropic provider (key or sign-in).
- `cli`: the live answer records the provider as well as the model and outcome.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- Code: new `iris/providers/anthropic_provider.py`; `iris/harness/gateway.py` (one registry entry); `iris/config.py` (per-provider default model, `ANTHROPIC_API_KEY`); `tests/live/test_live.py`; `docs/live-runs.md`; `.env.example`; README; `iris-app/CLAUDE.md` (allowed dependencies).
- Dependencies: adds `anthropic` (runtime), an explicit exception to the course's openai-only allowance per ADR-0003.
- Fixed course contracts unchanged: `LLMProvider.complete(messages, tools=None) -> LLMResponse`, `LLMResponse` built positionally with `tool_calls` explicit (ADR-0002).
- Closes the deferred bug `iris-aex.1.26` once AC1 and AC5 pass live on Claude.
