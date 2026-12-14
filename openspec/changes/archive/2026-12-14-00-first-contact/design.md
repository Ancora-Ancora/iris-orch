# Design

## Context

`iris-app` is empty apart from a README (greenfield). The course spec `materiali/L7-materiali/spec-00_first_contact.md` fixes the contracts (file paths and signatures of `LLMProvider`, `LLMResponse`, `ToolCall`, `Usage`, `load_system_prompt`, `iris/llm_hello.py`, `SOUL.md`) and allows only `openai` and `pytest` as dependencies, with no agent framework and no orchestration. Per ADR-0001 this is the start of the one `iris` package later slices extend. Motivation: see proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- The fixed contracts exactly as declared, so later slices build on them unchanged.
- Every behaviour testable without the network, through a simulated provider.
- Adding a provider touches only the Gateway's registry and a new provider module.

**Non-Goals:**
- Structured output, tools, loop, context management, memory, model routing (course non-goals).
- Streaming, retries, timeouts tuning, async.
- Multi-user or any persistence.

## Decisions

### Layout

```
iris-app/
  pyproject.toml, requirements.txt, .env.example, .gitignore
  SOUL.md
  README.md, CLAUDE.md, docs/live-runs.md
  iris/
    __init__.py
    llm_hello.py                  entry point (contract)
    config.py                     Settings + .env parsing
    harness/__init__.py
    harness/gateway.py            LLMProvider (contract), create_provider, registry
    harness/prompt_loader.py      load_system_prompt (contract)
    schemas/__init__.py
    schemas/llm.py                LLMResponse, ToolCall, Usage (contract)
    providers/__init__.py
    providers/openai_provider.py  OpenAIProvider
  tests/
    fixtures/identity_a.md, identity_b.md
    fakes.py                      FakeProvider recording what it receives
    test_*.py
    live/test_live.py             @pytest.mark.live
```

`config.py` and `providers/` are ours, beyond the contracts; they add nothing to the fixed signatures.

### Schemas: frozen dataclasses

`LLMResponse(content: str, tool_calls: list[ToolCall], usage: Usage, finish_reason: str)`, `ToolCall(id, name, arguments: str)`, `Usage(input_tokens: int, output_tokens: int)`, all `@dataclass(frozen=True)`. No field has a default and `LLMResponse` is built positionally in exactly the contract's order (ADR-0002); every provider passes `tool_calls` explicitly (an empty list in this step). `finish_reason` is a plain `str` limited to the vocabulary in a module-level constant `FINISH_REASONS`. Alternative: pydantic, rejected (not an allowed dependency); `Enum`, rejected to keep the contract's plain field and JSON-friendliness.

### Gateway and provider factory

`gateway.py` holds the abstract `LLMProvider` with `complete(messages, tools=None) -> LLMResponse`, plus `create_provider(settings) -> LLMProvider` and a registry `{"openai": "iris.providers.openai_provider:OpenAIProvider"}` resolved with `importlib` only when selected (so importing the Gateway never imports `openai`). `register_provider(name, factory)` lets tests add a `FakeProvider`. Providers are built from `Settings` (key, model). Unknown name → `ValueError` listing `sorted(registry)`. Alternative: entry-point plugins, rejected as oversized for one or two providers.

### OpenAI provider

`client.responses.create(model=..., instructions=<system contents joined by "\n\n">, input=[{"role", "content"} for non-system messages], store=False)`; `tools` is accepted and ignored in this step (always `None`). Normalization:

| Responses API | Canonical |
|---|---|
| `output_text` | `content` (`""` if absent) |
| `usage.input_tokens`, `usage.output_tokens` | `Usage` (0 if `usage` is missing) |
| `status == "completed"` | `stop` |
| `status == "incomplete"`, `incomplete_details.reason == "max_output_tokens"` | `length` |
| `status == "incomplete"`, `reason == "content_filter"` | `content_filter` |
| function-call items in `output` | `tool_calls` (only if present; none in this step) → finish `tool_calls` |
| anything else | `other` |

The `openai` client is created in the constructor and can be injected (`client=`) so tests pass a fake client and check the request built. Vendor exceptions are re-raised as `ProviderError` (one class in `gateway.py`), with the vendor message, no retry (`max_retries=0` on the client).

### Identity and prompt loading

`load_system_prompt(identity_path)` reads UTF-8 each call (a leading BOM is dropped), `.strip()`s, raises `FileNotFoundError` naming the path when it is missing, and `ValueError` naming it when it is empty, unreadable (a directory, no permission) or not valid UTF-8. Path resolution lives in `config.py`: an explicit path (flag or `IRIS_IDENTITY`) is used as given (relative to cwd); the default `SOUL.md` resolves to `Path(iris.__file__).parent.parent / "SOUL.md"`. The entry point builds `[{"role": "system", "content": prompt}, {"role": "user", "content": question}]`.

### Configuration

`Settings` (frozen dataclass: `api_key`, `model`, `identity_path`, `identity_label`, `provider`) from `load_settings(cli_overrides, environ=os.environ, env_file=Path(".env"))`. `.env` parsing by hand: `KEY=VALUE`, `#` comments, blank lines, matching `'`/`"` quotes stripped, first `=` splits, a leading BOM dropped; no expansion, no multi-line, no `export` prefix, no inline comments (documented as unsupported). An unreadable or non-UTF-8 `.env` raises `ConfigError` naming it. Precedence CLI > `environ` > `.env` > default, where an empty value from any source counts as unset; `.env` never writes into `os.environ`. A missing key raises `ConfigError` naming `OPENAI_API_KEY` and both places to set it. The key is required for the `openai` provider only; the check happens in the provider factory call path before any call. `identity_label` is the path as the user gave it (or `SOUL.md` for the default), used in the verbose line.

### Entry point

`argparse` with `question` (nargs="+", joined by spaces), `--model`, `--identity`, `--verbose`. `main(argv=None) -> int` for testing; `if __name__ == "__main__": sys.exit(main())`. Content printed with `print(response.content)`; verbose line to `sys.stderr`. `ConfigError`, `FileNotFoundError`, `ValueError`, `ProviderError` → one line `iris: <message>` on stderr, return 1. argparse errors exit 2 by itself.

### Tests and live runs

`pytest.ini`-equivalent in `pyproject.toml`: `markers = ["live: calls the real model"]`, `addopts = "-m 'not live'"`. Unit tests use `FakeProvider` (registered via `register_provider`) and a fake OpenAI client. AC2 static check: parse `llm_hello.py` with `ast` and assert no import of `openai` or `iris.providers`. Live tests skip when `OPENAI_API_KEY` is unset; after each live session the runner appends a row to `docs/live-runs.md` (date UTC, change, model, test, pass/fail, tokens in/out, notes), failures included, never retried to a pass.

## Contract

N/A - no dependent repos touched.

## Risks / Trade-offs

- [The course model names (`gpt-6-luna`, ...) may vanish from the vendor catalogue] → model is configuration only; a live failure is recorded, then retried with another model as a new, separately recorded run.
- [Responses API field names in `openai` 3.x differ from what the normalization table assumes] → normalization is tested against fake objects shaped like the SDK's; the first live run confirms the shape and any mismatch becomes a bug, not a silent workaround.
- [AC5 markers depend on the model following the test identities] → live-only check, its outcome recorded; the network-free tests verify the prompts sent, which is what the code controls.
- [Hand-parsed `.env` is less complete than python-dotenv] → the format is specified narrowly and documented in `.env.example`.
