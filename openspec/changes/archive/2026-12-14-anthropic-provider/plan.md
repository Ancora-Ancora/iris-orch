# Anthropic Provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS can answer through Claude: an `anthropic` Provider behind the existing Gateway, selected with `IRIS_PROVIDER=anthropic`, with per-provider key and default model, and live runs parametrized by provider.

**Architecture:** One new module `iris/providers/anthropic_provider.py` registered lazily in the Gateway registry; `iris/config.py` resolves the provider first, then that provider's key and default model into the unchanged `Settings`. Nothing outside `iris/providers/` names a vendor. Every behaviour is tested with an injected fake client; live runs stay behind the `live` marker.

**Tech Stack:** Python 3.12+ (dev host 3.14), `openai`, `anthropic` (2.20+), `pytest`.

**Spec:** `openspec/changes/anthropic-provider/proposal.md`, `openspec/changes/anthropic-provider/specs/` (llm-gateway, configuration, cli), `openspec/changes/anthropic-provider/design.md` (binding). ADR-0002 (positional `LLMResponse`), ADR-0003 (Claude as an additional provider), in the orchestrator's `docs/adr/`.

**Worktree for every task:** `/home/pc/source/repos/iris/.worktrees/anthropic-provider/app` (branch `change/anthropic-provider`). Commands below run from there. Tests: `.venv/bin/python -m pytest -q`.

## Global Constraints

- Runtime dependencies exactly `openai>=3.68,<4` and `anthropic>=2.20,<3`; dev `pytest>=8`. Nothing else.
- Tests never hit the network: fake clients only; `anthropic` and `openai` are never imported by `iris/harness/gateway.py` or `iris/llm_hello.py`.
- Course contracts unchanged: `LLMProvider.complete(messages, tools=None) -> LLMResponse`; `LLMResponse(content, tool_calls, usage, finish_reason)` built with all four fields, `tool_calls` explicit (ADR-0002).
- Model defaults: `openai` → `gpt-6-luna`, `anthropic` → `claude-opus-5-5`; any other provider name → `gpt-6-luna`. `--model` / `IRIS_MODEL` always win.
- Anthropic call: `max_tokens=16000`, `max_retries=0`, no `thinking`, `output_config`, `fallbacks`, `betas` or streaming.
- Finish mapping: `end_turn`, `stop_sequence` → `stop`; `max_tokens` → `length`; `tool_use` → `tool_calls`; `refusal` → `content_filter`; anything else (`pause_turn`, `None`, unknown) → `other`.
- User-facing errors are one line (`iris: <message>`), no stack trace; all code, comments, docs and commits in English.
- Commit message format: `<bd-id> anthropic-provider: <summary>`, ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. `.env` holding `ANTHROPIC_API_KEY=` (empty) with provider `anthropic`: counts as unset, so the sign-in path is used and no empty key reaches the client (Task 2 test `test_empty_anthropic_key_counts_as_unset`).
2. A Claude answer with only a reasoning block and no text block: content is `""`, not an error (Task 3 test `test_answer_without_text_has_empty_content`).
3. A `TypeError` that is not the no-credentials one (a real bug) must still propagate, not become a config error (Task 3 test `test_other_type_error_propagates`).
4. Unit tests must never see a developer's Claude credentials: `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_PROFILE` cleared (Task 1).
5. A provider other than `openai`/`anthropic` (the test `fake`) keeps today's key (`OPENAI_API_KEY`) and model default, so existing entry-point tests stay green (Task 2 test `test_other_provider_keeps_openai_defaults`).

---

### Task 1: [iris-aex.2.1] Dependency, test isolation, CLAUDE.md rule

**Files:**
- Modify: `pyproject.toml` (`dependencies`), `requirements.txt`, `tests/conftest.py` (`ENVIRONMENT_VARIABLES`), `tests/test_conftest.py`, `CLAUDE.md`

**Interfaces:**
- Produces: `anthropic` importable in `.venv`; `tests.conftest.ENVIRONMENT_VARIABLES` including the three Anthropic variables.

- [ ] **Step 1: Write the failing test** — in `tests/test_conftest.py`, change `test_environment_variables_are_absent_in_a_normal_test` to expect the set `{"OPENAI_API_KEY", "IRIS_MODEL", "IRIS_IDENTITY", "IRIS_PROVIDER", "ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_PROFILE"}`, keeping the loop asserting none is in `os.environ`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_conftest.py` — expected: FAIL on the set comparison.
- [ ] **Step 3: Implement** — add the three names to `ENVIRONMENT_VARIABLES`; `pyproject.toml` `dependencies = ["openai>=3.68,<4", "anthropic>=2.20,<3"]`; add `anthropic>=2.20,<3` to `requirements.txt` after the `openai` line; in `CLAUDE.md` the dependency rule becomes "Dependencies are limited to `openai` and `anthropic` (runtime; `anthropic` per ADR-0003 in the orchestrator) and `pytest` (dev)..." and the configuration line names `ANTHROPIC_API_KEY` (or an `ant auth login` sign-in, for `IRIS_PROVIDER=anthropic`) and says `IRIS_MODEL` defaults per provider (`gpt-6-luna` for `openai`, `claude-opus-5-5` for `anthropic`).
- [ ] **Step 4: Run** `.venv/bin/pip install -q -e '.[dev]' && .venv/bin/python -c "import anthropic; print(anthropic.__version__)" && .venv/bin/python -m pytest -q` — expected: a 2.x version, all tests pass.
- [ ] **Step 5: Commit** `iris-aex.2.1 anthropic-provider: add the anthropic dependency and isolate tests from Claude credentials`

### Task 2: [iris-aex.2.2] Per-provider key and default model

**Files:**
- Modify: `iris/config.py`
- Test: `tests/test_config.py`

**Interfaces:**
- Produces (in `iris/config.py`): `DEFAULT_MODELS: dict[str, str] = {"openai": "gpt-6-luna", "anthropic": "claude-opus-5-5"}`; `API_KEY_VARIABLES: dict[str, str] = {"openai": "OPENAI_API_KEY", "anthropic": "ANTHROPIC_API_KEY"}`; `DEFAULT_MODEL = "gpt-6-luna"` kept as the fallback for other providers. `Settings` fields unchanged; `Settings.api_key` = the selected provider's key (other providers: `OPENAI_API_KEY`). `require_api_key` unchanged.

- [ ] **Step 1: Write the failing tests** in `tests/test_config.py` (use the existing `load(tmp_path, environ, env_text=None, cli=None)` helper):
  - `test_claude_default_model`: `load(tmp_path, {"IRIS_PROVIDER": "anthropic"})` → `model == "claude-opus-5-5"`, `provider == "anthropic"`.
  - `test_configured_model_wins_over_provider_default`: environ `{"IRIS_PROVIDER": "anthropic", "IRIS_MODEL": "claude-sonnet-5-5"}` → `model == "claude-sonnet-5-5"`; and with `cli={"model": "m"}` → `"m"`.
  - `test_anthropic_key_from_env_file`: `.env` `IRIS_PROVIDER=anthropic\nANTHROPIC_API_KEY=a-key\nOPENAI_API_KEY=o-key\n` → `api_key == "a-key"`.
  - `test_anthropic_without_key_has_no_key`: environ `{"IRIS_PROVIDER": "anthropic", "OPENAI_API_KEY": "o-key"}` → `api_key is None`.
  - `test_empty_anthropic_key_counts_as_unset`: `.env` `ANTHROPIC_API_KEY=\n`, environ `{"IRIS_PROVIDER": "anthropic"}` → `api_key is None`.
  - `test_other_provider_keeps_openai_defaults`: environ `{"IRIS_PROVIDER": "fake", "OPENAI_API_KEY": "k"}` → `api_key == "k"`, `model == "gpt-6-luna"`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_config.py` — expected: the new tests FAIL (model `gpt-6-luna`, key `o-key`).
- [ ] **Step 3: Implement** in `load_settings`: compute `provider = pick("IRIS_PROVIDER") or DEFAULT_PROVIDER` first, then `api_key = pick(API_KEY_VARIABLES.get(provider, "OPENAI_API_KEY"))` and `model = pick("IRIS_MODEL", "model") or DEFAULT_MODELS.get(provider, DEFAULT_MODEL)`. Update the module docstring only if it names a single default.
- [ ] **Step 4: Run** `.venv/bin/python -m pytest -q` — expected: all pass (existing config and entry-point tests unchanged).
- [ ] **Step 5: Commit** `iris-aex.2.2 anthropic-provider: resolve the key and default model of the selected provider`

### Task 3: [iris-aex.2.3] Anthropic provider and registry entry

**Files:**
- Create: `iris/providers/anthropic_provider.py`, `tests/test_anthropic_provider.py`
- Modify: `iris/harness/gateway.py` (`_REGISTRY`), `tests/test_gateway.py`

**Interfaces:**
- Consumes: `Settings`, `ConfigError` (`iris/config.py`); `LLMProvider`, `ProviderError` (`iris/harness/gateway.py`); `LLMResponse`, `ToolCall`, `Usage` (`iris/schemas/llm.py`).
- Produces: `class AnthropicProvider(LLMProvider)` with `__init__(self, settings: Settings, client: Any | None = None)` and `complete(self, messages: list[dict[str, str]], tools: list[dict] | None = None) -> LLMResponse`; module constants `MAX_TOKENS = 16000` and `NO_CREDENTIALS_PREFIX = "Could not resolve authentication method"`; registry entry `"anthropic": "iris.providers.anthropic_provider:AnthropicProvider"`. Task 4 replaces `anthropic.Anthropic` (as referenced from this module, i.e. `iris.providers.anthropic_provider.anthropic.Anthropic`) with a fake factory.

- [ ] **Step 1: Write the failing tests** in `tests/test_anthropic_provider.py`. Helpers: `make_settings(api_key="k", model="claude-opus-5-5")` (provider `"anthropic"`, identity as in `tests/test_openai_provider.py`); `make_response(content=None, stop_reason="end_turn", usage=...)` returning `SimpleNamespace(content=[...], usage=SimpleNamespace(input_tokens=12, output_tokens=5), stop_reason=...)` with default content `[SimpleNamespace(type="text", text="Ciao")]`; `FakeClient(response=None, error=None)` exposing `messages=SimpleNamespace(create=...)` and recording kwargs in `.calls`. Tests:
  - `test_system_messages_become_the_system_prompt`: messages `[system "S", user "Q"]` → the one request has `system == "S"`, `messages == [{"role": "user", "content": "Q"}]`, `max_tokens == 16000`, `model == "claude-opus-5-5"`, and no `thinking`/`fallbacks`/`betas` keys.
  - `test_several_system_messages_are_joined`: two system messages "A", "B" → `system == "A\n\nB"`.
  - `test_no_system_message_omits_system`: only a user message → `"system" not in request`.
  - `test_configured_claude_model_is_used`: model `"claude-sonnet-5-5"` → request `model == "claude-sonnet-5-5"`.
  - `test_text_parts_become_the_content`: content `[thinking block (type "thinking", thinking ""), text "Ci", text "ao"]` → `LLMResponse("Ciao", [], Usage(12, 5), "stop")` (compare to a positionally built instance).
  - `test_answer_without_text_has_empty_content`: content `[thinking block]` → `content == ""`.
  - `test_missing_usage_is_zero`: `usage=None` → `Usage(0, 0)`.
  - `test_finish_reasons` parametrized: `end_turn`→`stop`, `stop_sequence`→`stop`, `max_tokens`→`length`, `refusal`→`content_filter`, `pause_turn`→`other`, `None`→`other`, `"something_new"`→`other`.
  - `test_tool_use_blocks_become_tool_calls`: content `[SimpleNamespace(type="tool_use", id="tu_1", name="lookup", input={"q": "x"})]`, stop `tool_use` → `tool_calls == [ToolCall("tu_1", "lookup", '{"q": "x"}')]`, finish `tool_calls`.
  - `test_refusal_is_returned_not_rerouted`: stop `refusal` → exactly one call, its `model` is the configured one, finish `content_filter`.
  - `test_claude_error_is_not_retried`: client raising `anthropic.APIConnectionError(message="boom", request=httpx2.Request("POST", "https://api.anthropic.com/v1/messages") (the SDK 2.x HTTP library is `httpx2`, a dependency of `anthropic`))` → `ProviderError` whose message contains `"boom"`; `len(client.calls) == 1`.
  - `test_missing_credentials_is_config_error`: client raising `TypeError("Could not resolve authentication method. Expected one of api_key, auth_token, or credentials to be set. Or for the `Authorization` header to be explicitly omitted")` → `ConfigError` whose message contains `"ANTHROPIC_API_KEY"` and `"ant auth login"`.
  - `test_other_type_error_propagates`: client raising `TypeError("unexpected keyword")` → `TypeError`.
  - `test_default_client_gets_key_and_no_retries` and `test_default_client_without_key_leaves_credentials_to_the_sdk`: monkeypatch `iris.providers.anthropic_provider.anthropic.Anthropic` with a recorder → built with `{"api_key": "k", "max_retries": 0}`, resp. `{"api_key": None, "max_retries": 0}`, and no error at construction.
  - `test_created_through_registry`: with the recorder in place, `create_provider(make_settings())` is an `AnthropicProvider`.
  In `tests/test_gateway.py`: rename `test_importing_gateway_does_not_import_openai` to `test_importing_gateway_imports_no_vendor` asserting neither `openai` nor `anthropic` is in `sys.modules`; `test_unknown_provider_lists_known_ones` also asserts `"anthropic"` in the message; add `test_anthropic_entry_is_lazy`: `gateway._REGISTRY["anthropic"] == "iris.providers.anthropic_provider:AnthropicProvider"`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_anthropic_provider.py tests/test_gateway.py` — expected: FAIL (module missing, registry entry missing).
- [ ] **Step 3: Implement** `iris/providers/anthropic_provider.py` per design.md *Anthropic provider* and *Normalization*: client `anthropic.Anthropic(api_key=settings.api_key, max_retries=0)` when none is injected; one `self._client.messages.create(**request)`; `except anthropic.APIError as exc: raise ProviderError(str(exc)) from exc`; `except TypeError as exc:` re-raise unless `str(exc).startswith(NO_CREDENTIALS_PREFIX)`, else `raise ConfigError("no Claude credentials: set ANTHROPIC_API_KEY in the environment or in a .env file in the current directory, or sign in with `ant auth login`") from None`; tool arguments `json.dumps(block.input)`; `tools` accepted and ignored (comment as in the OpenAI provider). Read response fields with `getattr(..., None)` like the OpenAI provider. Add the registry entry.
- [ ] **Step 4: Run** `.venv/bin/python -m pytest -q` — expected: all pass.
- [ ] **Step 5: Commit** `iris-aex.2.3 anthropic-provider: add the Anthropic provider behind the Gateway`

### Task 4: [iris-aex.2.4] Entry point on the Anthropic provider

**Files:**
- Test: `tests/test_llm_hello.py` (production code changes only if a test fails for a real defect)

**Interfaces:**
- Consumes: `AnthropicProvider` and the module attribute `iris.providers.anthropic_provider.anthropic.Anthropic` (Task 3); `main(argv) -> int` (`iris/llm_hello.py`).

- [ ] **Step 1: Write the tests** in `tests/test_llm_hello.py`, with a fixture `claude_client(monkeypatch)` that sets `IRIS_PROVIDER=anthropic` and patches `iris.providers.anthropic_provider.anthropic.Anthropic` with a factory returning one fake client (as in Task 3; default answer text "Ciao", stop `end_turn`):
  - `test_answer_printed_through_claude`: `main(["Chi sei?"]) == 0`; stdout `"Ciao\n"`; exactly one request with `system == SOUL` and `messages == [{"role": "user", "content": "Chi sei?"}]`, `model == "claude-opus-5-5"`.
  - `test_no_claude_credentials_is_one_line`: the fake raises the no-credentials `TypeError` → `main(["Chi sei?"]) == 1`; stdout empty; stderr is one line starting `"iris: "` containing `ANTHROPIC_API_KEY` and `ant auth login`, and no `"Traceback"`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_llm_hello.py` — expected: PASS if Tasks 2–3 are right (this task proves the wiring); a failure is a real defect to fix in the smallest place.
- [ ] **Step 3: Run** `.venv/bin/python -m pytest -q` — expected: all pass.
- [ ] **Step 4: Commit** `iris-aex.2.4 anthropic-provider: prove the entry point on the Anthropic provider`

### Task 5: [iris-aex.2.5] Live runs per provider

**Files:**
- Create: `tests/live/credentials.py`
- Modify: `tests/live/test_live.py`, `docs/live-runs.md`, `tests/test_live_collection.py`

**Interfaces:**
- Produces: `def has_credentials(provider: str, environ: Mapping[str, str], env_file: Path, home: Path) -> bool` in `tests/live/credentials.py`: `openai` → `OPENAI_API_KEY` non-empty in `environ` or `env_file` (via `iris.config.parse_env_file`); `anthropic` → `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` non-empty in either, or `(home / ".config" / "anthropic").is_dir()` (existence only, never read); any other name → `False`. `PROVIDERS = ("openai", "anthropic")`.

- [ ] **Step 1: Write the failing tests** in `tests/test_live_collection.py`:
  - `test_live_tests_collected_with_marker`: also asserts `test_ac1_answer[openai]`, `test_ac1_answer[anthropic]`, `test_ac5_markers[openai]`, `test_ac5_markers[anthropic]` in the output.
  - `test_has_credentials` parametrized on `(provider, environ, env_text, make_profile_dir, expected)`: openai with/without `OPENAI_API_KEY` (env and `.env`); anthropic with `ANTHROPIC_API_KEY`, with `ANTHROPIC_AUTH_TOKEN`, with only the profile dir, with nothing (False), with an empty `ANTHROPIC_API_KEY=` in `.env` (False); `"other"` → False. Use `tmp_path` for `env_file` and `home`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_live_collection.py` — expected: FAIL.
- [ ] **Step 3: Implement** — `tests/live/credentials.py` as above; in `tests/live/test_live.py` replace the module-level `skipif` with a `provider` fixture parametrized over `PROVIDERS` that calls `pytest.skip(f"no credentials for {provider}")` unless `has_credentials(provider, os.environ, PROJECT_ROOT / ".env", Path.home())`; `_run(provider, *args)` passes `env={**os.environ, "IRIS_PROVIDER": provider}`; `test_ac1_answer(provider)` and `test_ac5_markers(provider)` keep their assertions. In `docs/live-runs.md`, the header becomes `| Date (UTC) | Provider | Change | Model | Test | Outcome | Tokens in/out | Notes |` with its separator row.
- [ ] **Step 4: Run** `.venv/bin/python -m pytest -q` and `.venv/bin/python -m pytest --collect-only -q -m live tests/live` — expected: all pass; four live ids collected. Do NOT run the live tests themselves.
- [ ] **Step 5: Commit** `iris-aex.2.5 anthropic-provider: run the live tests per provider and record the provider`

### Task 6: [iris-aex.2.6] Configuration example and docs

**Files:**
- Modify: `.env.example`, `README.md`, `CLAUDE.md` (commands block), `tests/test_repository.py`

- [ ] **Step 1: Write the failing test** in `tests/test_repository.py`: `test_env_example_keeps_model_and_provider_commented`: no active line starts with `IRIS_MODEL=`, `IRIS_PROVIDER=` or `ANTHROPIC_API_KEY=`; the file text contains `ANTHROPIC_API_KEY` and `ant auth login`. Keep `test_env_example_holds_only_placeholders`.
- [ ] **Step 2: Run** `.venv/bin/python -m pytest -q tests/test_repository.py` — expected: FAIL (`IRIS_MODEL=gpt-6-luna` is active).
- [ ] **Step 3: Implement** — `.env.example`: keep `OPENAI_API_KEY=your-openai-api-key`; commented lines `# IRIS_PROVIDER=anthropic`, `# ANTHROPIC_API_KEY=your-anthropic-api-key   (or sign in with ant auth login)`, `# IRIS_MODEL=...` explaining the per-provider default (`gpt-6-luna` / `claude-opus-5-5`), the existing commented `IRIS_IDENTITY` line. README: *Configuration* gains `ANTHROPIC_API_KEY`, per-provider `IRIS_MODEL` default, and a short "Using Claude" part (set `IRIS_PROVIDER=anthropic`; `ANTHROPIC_API_KEY` in `.env` or `ant auth login` with Anthropic's `ant` CLI, installed per https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart; unset `IRIS_MODEL` or pass `--model` when switching provider); *Tests* says live tests run per provider and skip one without credentials; *Requirement map* gains a row for change `anthropic-provider` (Anthropic provider, per-provider settings, live runs per provider → `iris/providers/anthropic_provider.py`, `iris/config.py`, `tests/live/` → `tests/test_anthropic_provider.py`, `tests/test_config.py`, `tests/test_llm_hello.py`, `tests/test_live_collection.py`). `CLAUDE.md` commands block: the run line says it needs `OPENAI_API_KEY`, or for `IRIS_PROVIDER=anthropic` `ANTHROPIC_API_KEY` / an `ant auth login` sign-in.
- [ ] **Step 4: Run** `.venv/bin/python -m pytest -q` — expected: all pass.
- [ ] **Step 5: Commit** `iris-aex.2.6 anthropic-provider: document Claude configuration and keep the example provider-neutral`
