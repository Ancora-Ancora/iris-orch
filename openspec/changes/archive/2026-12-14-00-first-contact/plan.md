# 00-first-contact Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task, with superpowers:test-driven-development for every task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS answers one question from the command line through a language model, with its identity loaded from `SOUL.md` and the vendor isolated behind the `LLMProvider` Gateway.

**Architecture:** One `iris` package (ADR-0001). `iris/schemas/llm.py` holds the Canonical response; `iris/harness/gateway.py` the abstract `LLMProvider`, `ProviderError` and a name → provider registry resolved lazily; `iris/providers/openai_provider.py` the only vendor code; `iris/config.py` the settings (CLI > environment > `.env` > default); `iris/harness/prompt_loader.py` the identity loader; `iris/llm_hello.py` the entry point, which names no vendor.

**Tech Stack:** Python >= 3.12 (3.14 available locally), `openai>=3.68,<4` (Responses API), `pytest>=8`. No other dependency.

**Spec:** `openspec/changes/00-first-contact/proposal.md`, `openspec/changes/00-first-contact/specs/` (`llm-gateway`, `identity`, `configuration`, `cli`), `openspec/changes/00-first-contact/design.md`. The OpenSpec change is the binding authority; this plan only adds decisions it leaves open. Source course spec: `materiali/L7-materiali/spec-00_first_contact.md` (contracts fixed; its reference solution `materiali/L7-materiali/00_first_contact/` must NOT be read).

**Worktree (every task):** `/home/pc/source/repos/iris/.worktrees/00-first-contact/app`, branch `change/00-first-contact`. All paths below are relative to it. Virtualenv: `.venv` (created in Task 1); run tests with `.venv/bin/python -m pytest -q`.

## Global Constraints

- Dependencies: only `openai` (runtime) and `pytest` (dev). No python-dotenv, no pydantic, no agent framework.
- Fixed contracts (course spec, never change their names or signatures): `iris/harness/gateway.py` `LLMProvider` (abstract) with `complete(messages, tools=None) -> LLMResponse`; `iris/schemas/llm.py` `LLMResponse(content, tool_calls: list[ToolCall], usage: Usage, finish_reason)`, `ToolCall(id, name, arguments)`, `Usage(input_tokens, output_tokens)`; `iris/harness/prompt_loader.py` `load_system_prompt(identity_path: str) -> str`; `iris/llm_hello.py`; `SOUL.md`.
- `messages` is a list of `{"role", "content"}` dicts, roles `system`, `user`, `assistant`.
- Finish-reason vocabulary: `stop`, `length`, `tool_calls`, `content_filter`, `other`. Vendor translation stays inside the provider.
- `ToolCall.arguments` is the raw JSON string from the model. In this step `tool_calls` is always `[]`.
- Settings: `OPENAI_API_KEY`, `IRIS_MODEL` (default `gpt-6-luna`), `IRIS_IDENTITY` (default `SOUL.md`), `IRIS_PROVIDER` (default `openai`).
- Tests never hit the network. Live tests carry `@pytest.mark.live` and are excluded by default (`addopts = "-m 'not live'"`).
- Every file, comment and commit message in English. Commit message format: `<bd-id> 00-first-contact: <summary>`.
- No credential in any versioned file.

## Decisions this plan adds

- `LLMResponse` is `@dataclass(frozen=True, kw_only=True)`: fields stay in the contract's order (`content`, `tool_calls`, `usage`, `finish_reason`) even though only `tool_calls` has a default; construction is always by keyword.
- Provider factories have the signature `Callable[[Settings], LLMProvider]`. The registry maps a name to either a `"module:attr"` string (imported on selection) or a factory callable (from `register_provider`).
- `Settings.api_key` is `str | None`; `config.require_api_key(settings) -> str` raises `ConfigError`. The OpenAI provider calls it in its constructor when no `client` is injected, so the missing-key error fires before any client exists or call is made.
- An environment variable or `.env` value that is an empty string counts as unset (the next source or the default applies).
- `.env.example` keeps `IRIS_IDENTITY` commented out: an uncommented relative value would make it an explicit path, resolved against the current directory, and break the default-from-anywhere rule.
- `tests/` is a package (`tests/__init__.py`), and `pyproject.toml` sets `pythonpath = ["."]`, so tests import `from tests.fakes import FakeProvider`.

## Review Focus

1. A question typed without quotes (`python -m iris.llm_hello Chi sei?`) is joined with spaces into one question, not rejected. Test in Task 8.
2. A `.env` value containing `=` (`OPENAI_API_KEY=abc=def`) keeps everything after the first `=`. Test in Task 3.
3. Whitespace around key and value (`IRIS_MODEL = gpt-6-astra`) is stripped, and an empty value (`IRIS_MODEL=`) means unset. Test in Task 3.
4. An identity with Italian accented letters (`è`, `à`) loads as UTF-8 whatever the locale. Test in Task 4.
5. A vendor answer with no `output_text` and no `usage` normalizes to `content=""`, zero tokens, and the CLI prints an empty line with exit 0 rather than crashing. Tests in Tasks 7 and 8.

---

### Task 1: [iris-aex.1.1] Package scaffolding

**Files:**
- Create: `pyproject.toml`, `requirements.txt`, `.env.example`, `iris/__init__.py`, `iris/harness/__init__.py`, `iris/schemas/__init__.py`, `iris/providers/__init__.py`, `tests/__init__.py`
- Modify: `.gitignore` (existing GitHub Python template: ensure `.env`, `.venv/` and the pytest/pycache entries are present; add only what is missing)
- Test: `tests/test_repository.py`

**Interfaces:**
- Produces: installable package `iris` (`pip install -e '.[dev]'`), the `live` marker, `addopts = "-m 'not live'"`, `pythonpath = ["."]`, `testpaths = ["tests"]`.

- [ ] **Step 1: Write the failing tests** in `tests/test_repository.py`:
  - `test_env_is_git_ignored`: `subprocess.run(["git", "check-ignore", "-q", ".env"], cwd=<repo root>)` has returncode 0.
  - `test_env_example_holds_only_placeholders`: `.env.example` exists; its non-comment lines include `OPENAI_API_KEY=your-openai-api-key`; no line matches `re.compile(r"sk-[A-Za-z0-9_-]{16,}")`.
  - `test_env_example_keeps_identity_commented`: no non-comment line starts with `IRIS_IDENTITY=`.
- [ ] **Step 2:** Create `pyproject.toml` first (setuptools backend, project `iris`, version `0.1.0`, `requires-python = ">=3.12"`, dependencies `["openai>=3.68,<4"]`, optional `dev = ["pytest>=8"]`, packages found with `include = ["iris*"]`; `[tool.pytest.ini_options]` with `markers = ["live: calls the real model"]`, `addopts = "-m 'not live'"`, `pythonpath = ["."]`, `testpaths = ["tests"]`) and the empty `__init__.py` files; `python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'` succeeds. Run `.venv/bin/python -m pytest -q`: the three tests FAIL (no `.env.example`).
- [ ] **Step 3:** Write `requirements.txt` (`openai>=3.68,<4` and `pytest>=8`), `.env.example`:
  ```
  # Copy this file to .env and fill in your values. Never commit .env.
  OPENAI_API_KEY=your-openai-api-key
  IRIS_MODEL=gpt-6-luna
  # IRIS_PROVIDER=openai
  # IRIS_IDENTITY=path/to/identity.md   (relative to the current directory; unset = the project's SOUL.md)
  ```
  and complete `.gitignore`.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q` → 3 passed.
- [ ] **Step 5: Commit** `iris-aex.1.1 00-first-contact: scaffold the iris package and test harness`

### Task 2: [iris-aex.1.2] Canonical response schemas

**Files:**
- Create: `iris/schemas/llm.py`
- Test: `tests/test_schemas.py`

**Interfaces:**
- Consumes: Task 1 package.
- Produces: `FINISH_REASONS: tuple[str, ...] = ("stop", "length", "tool_calls", "content_filter", "other")`; `@dataclass(frozen=True) class Usage(input_tokens: int, output_tokens: int)`; `@dataclass(frozen=True) class ToolCall(id: str, name: str, arguments: str)`; `@dataclass(frozen=True, kw_only=True) class LLMResponse(content: str, tool_calls: list[ToolCall] = field(default_factory=list), usage: Usage, finish_reason: str)`.

- [ ] **Step 1: Write the failing tests**: `test_response_holds_content_usage_and_finish` (fields read back), `test_tool_calls_default_to_empty_list` (`LLMResponse(content="x", usage=Usage(1, 2), finish_reason="stop").tool_calls == []`, and two instances do not share the list), `test_response_is_immutable` (assigning `content` raises `dataclasses.FrozenInstanceError`; same for `Usage` and `ToolCall`), `test_tool_call_arguments_is_raw_json_string` (`ToolCall("c1", "f", '{"a": 1}').arguments == '{"a": 1}'`), `test_finish_reasons_vocabulary` (`FINISH_REASONS == ("stop", "length", "tool_calls", "content_filter", "other")`).
- [ ] **Step 2:** Run `.venv/bin/python -m pytest tests/test_schemas.py -q` → FAIL (module missing).
- [ ] **Step 3:** Implement the three dataclasses and the constant exactly as in Interfaces.
- [ ] **Step 4:** Tests PASS.
- [ ] **Step 5: Commit** `iris-aex.1.2 00-first-contact: add the canonical response schemas`

### Task 3: [iris-aex.1.3] Settings and .env parsing

**Files:**
- Create: `iris/config.py`
- Test: `tests/test_config.py`

**Interfaces:**
- Consumes: Task 1 package.
- Produces:
  - `class ConfigError(Exception)`.
  - `@dataclass(frozen=True) class Settings(api_key: str | None, model: str, identity_path: Path, identity_label: str, provider: str)`.
  - `PROJECT_ROOT: Path = Path(iris.__file__).resolve().parent.parent`.
  - `parse_env_file(path: Path) -> dict[str, str]` (missing file → `{}`).
  - `load_settings(cli_overrides: Mapping[str, str | None] | None = None, environ: Mapping[str, str] | None = None, env_file: Path | None = None) -> Settings`; `cli_overrides` keys `"model"` and `"identity"` (value `None` = not given); `environ` defaults to `os.environ`, `env_file` to `Path(".env")` (current directory). Never writes into `os.environ`.
  - `require_api_key(settings: Settings) -> str`: raises `ConfigError("OPENAI_API_KEY is not set: set it in the environment or in a .env file in the current directory (see .env.example)")` when `api_key` is `None`.
  - Identity: explicit value (CLI or `IRIS_IDENTITY`, from env or `.env`) → `identity_path = Path(value)` (relative to cwd), `identity_label = value`; none → `identity_path = PROJECT_ROOT / "SOUL.md"`, `identity_label = "SOUL.md"`.

- [ ] **Step 1: Write the failing tests** (each with `tmp_path` and an explicit `environ` dict; `env_file=tmp_path / ".env"`):
  - `test_defaults_apply_when_unset`: environ `{"OPENAI_API_KEY": "k"}`, no `.env` → `model == "gpt-6-luna"`, `provider == "openai"`, `identity_label == "SOUL.md"`, `identity_path == PROJECT_ROOT / "SOUL.md"`.
  - `test_env_file_provides_key_and_model` (AC6): `.env` with `OPENAI_API_KEY=from-file` and `IRIS_MODEL=gpt-6-astra`, empty environ → both read.
  - `test_environment_wins_over_env_file`: `IRIS_MODEL` in both, different → environ's value.
  - `test_command_line_wins_over_environment`: environ `IRIS_MODEL=a`, `cli_overrides={"model": "b"}` → `"b"`.
  - `test_env_file_comments_blanks_and_quotes`: `.env` = `"# comment\n\nIRIS_MODEL=\"gpt-6-astra\"\nIRIS_PROVIDER='x'\n"` → model `gpt-6-astra`, provider `x`.
  - `test_value_keeps_text_after_first_equals`: `OPENAI_API_KEY=abc=def` → `"abc=def"`.
  - `test_whitespace_stripped_and_empty_means_unset`: `.env` `IRIS_MODEL = gpt-6-astra`, environ `IRIS_MODEL=""` → `gpt-6-astra`; `.env` `IRIS_MODEL=` alone → `gpt-6-luna`.
  - `test_no_env_file_is_not_an_error`: environ key only, `env_file` missing → succeeds with the environ key.
  - `test_env_file_does_not_touch_os_environ`: after `load_settings(environ={}, env_file=<file with IRIS_MODEL>)`, `"IRIS_MODEL" not in os.environ` (use `monkeypatch.delenv("IRIS_MODEL", raising=False)` first).
  - `test_default_identity_from_another_directory`: `monkeypatch.chdir(tmp_path)`, no identity configured → `identity_path == PROJECT_ROOT / "SOUL.md"` and that path's parent holds `pyproject.toml`.
  - `test_explicit_relative_identity`: `cli_overrides={"identity": "ids/me.md"}` → `identity_path == Path("ids/me.md")`, `identity_label == "ids/me.md"`; same through environ `IRIS_IDENTITY`.
  - `test_require_api_key_names_both_places`: settings without key → `ConfigError` whose message contains `OPENAI_API_KEY`, `environment` and `.env`.
- [ ] **Step 2:** Run `.venv/bin/python -m pytest tests/test_config.py -q` → FAIL.
- [ ] **Step 3:** Implement per Interfaces. `.env` line rules: strip the line; skip empty and `#`-prefixed; skip lines without `=`; split on the first `=`; strip key and value; remove one pair of matching surrounding `'` or `"`. No expansion, no multi-line, no `export`.
- [ ] **Step 4:** Tests PASS.
- [ ] **Step 5: Commit** `iris-aex.1.3 00-first-contact: read settings from the environment and .env`

### Task 4: [iris-aex.1.6] Identity loader

**Files:**
- Create: `iris/harness/prompt_loader.py`
- Test: `tests/test_prompt_loader.py`

**Interfaces:**
- Consumes: Task 1 package.
- Produces: `load_system_prompt(identity_path: str | os.PathLike[str]) -> str`: reads the file as UTF-8 on every call, returns it `.strip()`ped; missing → `FileNotFoundError(f"identity file not found: {identity_path}")`; empty or whitespace-only → `ValueError(f"identity file is empty: {identity_path}")`.

- [ ] **Step 1: Write the failing tests**: `test_returns_stripped_content` (`"\n  Sei IRIS.\n\n"` → `"Sei IRIS."`), `test_reads_afresh_on_every_call` (write, load, rewrite, load → second value is the new text), `test_missing_file_names_it` (`FileNotFoundError`, path string in `str(exc)`), `test_empty_file_names_it` (`"  \n"` → `ValueError`, path in message), `test_utf8_accents_regardless_of_locale` (file written with `encoding="utf-8"` holding `"Perché è così"`; `monkeypatch.setattr(locale, "getpreferredencoding", lambda *a, **k: "ascii")`; content read back equal).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement with `Path(identity_path).read_text(encoding="utf-8")`, raising the two errors above (check existence via catching `FileNotFoundError` and re-raising with the message).
- [ ] **Step 4:** Tests PASS.
- [ ] **Step 5: Commit** `iris-aex.1.6 00-first-contact: load the identity into the system prompt`

### Task 5: [iris-aex.1.7] SOUL.md and test identities

**Files:**
- Create: `SOUL.md`, `tests/fixtures/identity_a.md`, `tests/fixtures/identity_b.md`
- Test: `tests/test_identity_files.py`

**Interfaces:**
- Produces: `SOUL.md` at the repo root (the `PROJECT_ROOT / "SOUL.md"` of Task 3); fixtures at `tests/fixtures/identity_a.md` (marker `PERSONALE`) and `tests/fixtures/identity_b.md` (marker `UFFICIO`), used by Tasks 8 and 9.

- [ ] **Step 1: Write the failing tests**: `test_soul_has_the_five_sections` (`SOUL.md` contains the headings `## Who you are`, `## Tone`, `## Rules`, `## Boundaries`, `## What you cannot do yet`, in that order), `test_soul_tells_iris_to_reply_in_italian` (contains `Reply in Italian unless asked otherwise.`), `test_soul_states_current_limits` (the *What you cannot do yet* section mentions memory of past conversations, tools and actions: `"memory"`, `"tools"`, `"actions"` in it, case-insensitive), `test_fixture_a_declares_personale` and `test_fixture_b_declares_ufficio` (A contains `PERSONALE` and not `UFFICIO`; B the reverse).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Write `SOUL.md` in English, personal mode: title `# IRIS`, then the five sections (who it is: a personal assistant for one person; tone: direct, warm, concise; rules: includes the exact line `Reply in Italian unless asked otherwise.`, say when it does not know; boundaries: no invented facts, no pretending to act; what you cannot do yet: no memory of past conversations, no tools, no actions in the world, one question one answer). Fixtures: a short identity each whose instruction is `Begin every answer with the word PERSONALE.` (A) / `Begin every answer with the word UFFICIO.` (B), plus one line of role.
- [ ] **Step 4:** Tests PASS.
- [ ] **Step 5: Commit** `iris-aex.1.7 00-first-contact: write SOUL.md and the two test identities`

### Task 6: [iris-aex.1.4] Gateway, registry and FakeProvider

**Files:**
- Create: `iris/harness/gateway.py`, `tests/fakes.py`, `tests/conftest.py`
- Test: `tests/test_gateway.py`

**Interfaces:**
- Consumes: `LLMResponse`, `ToolCall`, `Usage` (Task 2); `Settings` (Task 3).
- Produces:
  - `class ProviderError(Exception)`.
  - `class LLMProvider(abc.ABC)` with `@abstractmethod complete(self, messages: list[dict[str, str]], tools: list[dict] | None = None) -> LLMResponse`.
  - `ProviderFactory = Callable[[Settings], LLMProvider]`; module dict `_REGISTRY: dict[str, str | ProviderFactory] = {"openai": "iris.providers.openai_provider:OpenAIProvider"}`.
  - `register_provider(name: str, factory: ProviderFactory) -> None`.
  - `create_provider(settings: Settings) -> LLMProvider`: looks up `settings.provider`; a string entry is imported with `importlib.import_module` + `getattr` and called with `settings`; unknown → `ValueError(f"unknown provider '{name}': known providers are {', '.join(sorted(_REGISTRY))}")`.
  - `tests/fakes.py`: `FakeProvider(LLMProvider)` with `__init__(self, response: LLMResponse | None = None, error: Exception | None = None)`, attributes `calls: list[list[dict[str, str]]]` (a copy of each `messages`), `tools_seen: list`, `settings: Settings | None`; `complete` records, then raises `error` if set, else returns `response` (default `LLMResponse(content="Ciao", usage=Usage(12, 5), finish_reason="stop")`).
  - `tests/conftest.py`: an autouse fixture `clean_environment` that `monkeypatch.delenv(..., raising=False)`s `OPENAI_API_KEY`, `IRIS_MODEL`, `IRIS_IDENTITY` and `IRIS_PROVIDER`, so the developer's own environment never changes a test's outcome (the live tests in Task 9 run in subprocesses and are unaffected); and fixture `fake_provider` that snapshots `gateway._REGISTRY`, creates a `FakeProvider`, registers it as `"fake"` with a factory that stores the given `settings` on it and returns it, sets `IRIS_PROVIDER=fake` via `monkeypatch.setenv`, yields the fake, then restores the registry.

- [ ] **Step 1: Write the failing tests**: `test_default_provider_is_openai_path` (`_REGISTRY["openai"] == "iris.providers.openai_provider:OpenAIProvider"`), `test_registered_provider_is_created_with_settings` (register a factory, `create_provider(Settings(..., provider="fake"))` returns it and it received the settings), `test_unknown_provider_lists_known_ones` (`provider="nope"` → `ValueError` whose message has `nope` and `openai`; the fake registered beside it records no call), `test_llm_provider_is_abstract` (`LLMProvider()` raises `TypeError`), `test_importing_gateway_does_not_import_openai` (`subprocess.run([sys.executable, "-c", "import sys, iris.harness.gateway; assert 'openai' not in sys.modules"])` returncode 0), `test_fake_provider_records_messages_and_tools`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement per Interfaces. `gateway.py` imports only the standard library, `iris.schemas.llm` and (under `TYPE_CHECKING` or directly) `iris.config.Settings`.
- [ ] **Step 4:** Tests PASS.
- [ ] **Step 5: Commit** `iris-aex.1.4 00-first-contact: add the gateway interface and provider registry`

### Task 7: [iris-aex.1.5] OpenAI provider

**Files:**
- Create: `iris/providers/openai_provider.py`
- Test: `tests/test_openai_provider.py`

**Interfaces:**
- Consumes: `LLMProvider`, `ProviderError` (Task 6); `LLMResponse`, `ToolCall`, `Usage` (Task 2); `Settings`, `require_api_key` (Task 3).
- Produces: `class OpenAIProvider(LLMProvider)` with `__init__(self, settings: Settings, client: Any | None = None)`: with no `client`, calls `require_api_key(settings)` first, then builds `openai.OpenAI(api_key=..., max_retries=0)`; `complete(messages, tools=None) -> LLMResponse` calls `client.responses.create(model=settings.model, instructions=<system contents joined by "\n\n">, input=[{"role": m["role"], "content": m["content"]} for non-system m], store=False)` (omit `instructions` when there is no system message; `tools` accepted and ignored), exactly once.
- Normalization (design table): `content = response.output_text or ""` (missing attribute → `""`); `usage` missing → `Usage(0, 0)`; `function_call` items in `response.output` → `ToolCall(id=item.call_id, name=item.name, arguments=item.arguments)` and finish `tool_calls`; else `status == "completed"` → `stop`; `status == "incomplete"` with `incomplete_details.reason == "max_output_tokens"` → `length`, `== "content_filter"` → `content_filter`; anything else → `other`. `openai.OpenAIError` from the call → `ProviderError(str(exc))`, raised `from exc`.

- [ ] **Step 1: Write the failing tests**, with a fake client (`types.SimpleNamespace` objects shaped like the SDK's: `client.responses.create(**kwargs)` records `kwargs` and returns a response or raises) and `Settings(api_key="k", model="gpt-6-luna", ...)`:
  - `test_system_messages_become_instructions`: request `instructions == "S"`, `input == [{"role": "user", "content": "Q"}]`, `store is False`.
  - `test_configured_model_is_used`: model `gpt-6.1-sol` → request `model == "gpt-6.1-sol"`.
  - `test_completed_answer_normalized` (AC3): `output_text="Ciao"`, usage 12/5, `status="completed"`, `output=[]` → `LLMResponse(content="Ciao", tool_calls=[], usage=Usage(12, 5), finish_reason="stop")`.
  - `test_truncated_maps_to_length`, `test_filtered_maps_to_content_filter`, `test_unknown_status_maps_to_other` (`status="failed"`).
  - `test_function_call_items_become_tool_calls`: one `function_call` item → one `ToolCall`, finish `tool_calls`.
  - `test_missing_text_and_usage_normalize_to_empty`: no `output_text`, `usage=None` → `content=""`, `Usage(0, 0)`.
  - `test_vendor_error_is_not_retried`: client raises `openai.OpenAIError("boom")` → `ProviderError` with `boom`; exactly one call recorded.
  - `test_missing_key_fails_before_client`: `Settings(api_key=None, ...)`, no client → `ConfigError`.
  - `test_default_client_has_no_retries`: `monkeypatch.setattr(openai, "OpenAI", recorder)` → built with `api_key="k"` and `max_retries=0`.
  - `test_created_through_registry`: `create_provider(Settings(api_key="k", provider="openai", ...))` with `openai.OpenAI` monkeypatched → `isinstance(..., OpenAIProvider)`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement per Interfaces; all vendor-specific names stay in this module.
- [ ] **Step 4:** Tests PASS; whole suite PASS.
- [ ] **Step 5: Commit** `iris-aex.1.5 00-first-contact: add the OpenAI provider on the Responses API`

### Task 8: [iris-aex.1.8] Entry point llm_hello

**Files:**
- Create: `iris/llm_hello.py`
- Test: `tests/test_llm_hello.py`

**Interfaces:**
- Consumes: `load_settings`, `ConfigError` (Task 3); `load_system_prompt` (Task 4); `create_provider`, `ProviderError` (Task 6); `fake_provider` fixture and `FakeProvider` (Task 6); fixtures of Task 5.
- Produces: `main(argv: list[str] | None = None) -> int`; module run as `python -m iris.llm_hello [--verbose] [--model M] [--identity PATH] question...`. Flow: parse args (`question` `nargs="+"`, joined with `" "`) → `load_settings({"model": args.model, "identity": args.identity})` → `create_provider(settings)` → `load_system_prompt(settings.identity_path)` → one `provider.complete([{"role": "system", "content": prompt}, {"role": "user", "content": question}])` → `print(response.content)`; with `--verbose`, then to stderr `[model=<settings.model> identity=<settings.identity_label> tokens in=<n> out=<n> finish=<reason>]`. `ConfigError`, `FileNotFoundError`, `ValueError`, `ProviderError` → stderr `iris: <message>`, return 1. Imports neither `openai` nor anything from `iris.providers`.

- [ ] **Step 1: Write the failing tests** (all use `fake_provider`, `monkeypatch.chdir(tmp_path)` so no stray `.env` is read, `capsys`):
  - `test_answer_printed` (AC1): `main(["Chi sei?"]) == 0`; stdout `"Ciao\n"`; `len(fake.calls) == 1`; messages are `[system: <SOUL.md stripped>, user: "Chi sei?"]`.
  - `test_unquoted_question_is_joined`: `main(["Chi", "sei?"])` → user content `"Chi sei?"`.
  - `test_verbose_line`: `main(["--verbose", "Chi sei?"])` → stdout `"Ciao\n"` only; stderr `"[model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]\n"`.
  - `test_model_override`: `--model gpt-6.1-sol` → `fake.settings.model == "gpt-6.1-sol"`.
  - `test_identity_override`: `--identity <abs path of tests/fixtures/identity_b.md>` → system content equals that file's stripped text.
  - `test_truncated_answer_is_not_an_error`: fake answers finish `length` → exit 0, content printed, stderr has `finish=length`.
  - `test_empty_answer_prints_empty_line`: content `""` → stdout `"\n"`, exit 0.
  - `test_missing_question_is_usage_error`: `main([])` raises `SystemExit` with code 2.
  - `test_provider_failure_is_one_line`: fake `error=ProviderError("boom")` → exit 1; stderr exactly `"iris: boom\n"`; no `Traceback`.
  - `test_missing_identity_makes_no_call`: `--identity missing.md` → exit 1, stderr names `missing.md`, `fake.calls == []`.
  - `test_second_provider_needs_no_caller_change` (AC2): with `IRIS_PROVIDER=fake` the answer comes from the fake.
  - `test_entry_point_references_no_vendor` (AC2): `ast` walk of `iris/llm_hello.py`: no `Import`/`ImportFrom` whose module is `openai`, starts with `openai.`, or starts with `iris.providers`.
  - `test_identity_content_in_system_prompt` (AC4) and `test_edited_identity_picked_up` (identity in `tmp_path`, two `main` calls with an edit between → second system message is the edited text).
  - `test_two_identities_two_prompts` (AC5): same question with `identity_a.md` then `identity_b.md` → system messages contain `PERSONALE` then `UFFICIO`.
  - `test_starts_from_env_file` (AC6): `IRIS_PROVIDER` unset via `monkeypatch.delenv`, `.env` in `tmp_path` with `OPENAI_API_KEY=from-file`, `IRIS_MODEL=gpt-6-astra`, `IRIS_PROVIDER=fake` → `fake.settings.api_key == "from-file"`, `model == "gpt-6-astra"`.
  - `test_no_key_anywhere`: no `fake_provider`; `monkeypatch.delenv` `OPENAI_API_KEY` and `IRIS_PROVIDER`; `monkeypatch.setattr(openai, "OpenAI", <raises AssertionError if called>)` → exit 1; stderr mentions `OPENAI_API_KEY`, `environment` and `.env`.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement per Interfaces, with `if __name__ == "__main__": sys.exit(main())`.
- [ ] **Step 4:** Whole suite PASS.
- [ ] **Step 5: Commit** `iris-aex.1.8 00-first-contact: add the llm_hello entry point`

### Task 9: [iris-aex.1.9] Live tests and live-run log

**Files:**
- Create: `tests/live/__init__.py`, `tests/live/test_live.py`, `docs/live-runs.md`
- Test: `tests/test_live_collection.py`

**Interfaces:**
- Consumes: entry point (Task 8), fixtures (Task 5), `load_settings` (Task 3).
- Produces: `python -m pytest -m live` runs AC1 and AC5 against the real model; `docs/live-runs.md` where `/mra-verify` appends rows.

- [ ] **Step 1: Write the failing test** `tests/test_live_collection.py`: `test_live_tests_not_collected_by_default` (`subprocess.run([sys.executable, "-m", "pytest", "--collect-only", "-q", "tests/live"], cwd=<repo root>)` output has no `test_live.py::` line) and `test_live_tests_collected_with_marker` (same with `-m live` lists `test_ac1_answer` and `test_ac5_markers`).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Write `tests/live/test_live.py`: module-level `pytestmark = [pytest.mark.live, pytest.mark.skipif(load_settings().api_key is None, reason="OPENAI_API_KEY not set")]` (settings read with cwd = repo root, so `.env` counts); `test_ac1_answer` runs `[sys.executable, "-m", "iris.llm_hello", "--verbose", "Chi sei?"]` with `cwd=<repo root>`, asserts exit 0 and non-empty stdout, and prints the stderr verbose line; `test_ac5_markers` runs the same question with `--identity tests/fixtures/identity_a.md` then `identity_b.md`, asserting `PERSONALE` in the first stdout and `UFFICIO` in the second. Write `docs/live-runs.md`: title, the rule `Every live run is recorded here, failures included. A failed run is never retried until it passes: a new attempt is a new row.`, and the table header `| Date (UTC) | Change | Model | Test | Outcome | Tokens in/out | Notes |` with its separator row and no data rows.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q` PASS and collects no live test; `.venv/bin/python -m pytest -m live --collect-only -q` lists the two. Do NOT run them live here: the real run and its row belong to `/mra-verify`.
- [ ] **Step 5: Commit** `iris-aex.1.9 00-first-contact: add the live tests and the live-run log`

### Task 10: [iris-aex.1.10] README and CLAUDE.md

**Files:**
- Modify: `README.md`
- Create: `CLAUDE.md`

**Interfaces:**
- Consumes: everything above.

- [ ] **Step 1:** Write `README.md`: what IRIS is at this step (one question, one answer); setup (`python3 -m venv .venv`, `.venv/bin/pip install -e '.[dev]'`); configuration (`cp .env.example .env`, the four settings, precedence CLI > environment > `.env` > default, `.env` format); usage with the course exercise commands (`python -m iris.llm_hello "Chi sei?"`, `--verbose`, `--model gpt-6.1-sol`, `--identity tests/fixtures/identity_a.md` / `identity_b.md`); tests (`python -m pytest -q`) and live runs (`python -m pytest -m live`, recorded in `docs/live-runs.md`); a requirement map table R1–R6 and AC1–AC6 → files and test names (from Tasks 1–9).
- [ ] **Step 2:** Write `CLAUDE.md` for agents: setup, test, live and run commands as above; rules: tests never hit the network; live runs only on request, every run recorded in `docs/live-runs.md`, failures included, never retried to a pass; dependencies limited to `openai` and `pytest`; the fixed course contracts must not change.
- [ ] **Step 3: Verify** in a fresh venv: `python3 -m venv /tmp/<scratch>/v && /tmp/<scratch>/v/bin/pip install -e '.[dev]' && /tmp/<scratch>/v/bin/python -m pytest -q` (pass), `... -m pytest -m live --collect-only -q` (two tests), and `env -u OPENAI_API_KEY /tmp/<scratch>/v/bin/python -m iris.llm_hello "Chi sei?"` from a directory without `.env` → exit 1 with the `OPENAI_API_KEY` message (proves the run command wiring without the network). Every command the two files list is run once; none hits the network.
- [ ] **Step 4: Commit** `iris-aex.1.10 00-first-contact: document setup, usage and the requirement map`
