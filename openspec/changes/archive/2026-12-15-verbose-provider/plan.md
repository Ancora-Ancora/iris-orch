# verbose-provider Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The `--verbose` line of `python -m iris.llm_hello` names the selected provider as its first field.

**Architecture:** `iris/llm_hello.py` already holds the loaded `Settings`; it prints `settings.provider` first in the verbose line. No other module changes.

**Tech Stack:** Python 3.12+, pytest.

**Spec:** `openspec/changes/verbose-provider/proposal.md`, `openspec/changes/verbose-provider/specs/cli/spec.md`, `openspec/changes/verbose-provider/design.md`

## Global Constraints

- Line format, exact: `[provider=<provider> model=<model> identity=<file> tokens in=<n> out=<n> finish=<reason>]`, one line on standard error, after the answer; standard output holds only the answer.
- `<provider>` is the name as selected (`IRIS_PROVIDER`, default `openai`), printed unaltered.
- Fixed course contracts unchanged: `LLMProvider.complete(messages, tools=None) -> LLMResponse`, `iris/llm_hello.py` keeps its options; no new method or attribute on `LLMProvider`.
- Tests never hit the network.

## Review Focus

- A provider registered under a non-vendor name (the test fake `fake`) → the line shows that name unaltered; covered by the existing override test, which keeps running on `fake` and must not assert a vendor name.
- `--verbose` with `--model`/`--identity` overrides → `provider=` still first, the overrides shown after it; `test_verbose_labels_show_overrides` stays green.
- A non-`stop` finish → the line still has `provider=` first and `finish=length`; `test_truncated_answer_is_not_an_error` stays green.

---

### Task 1: [iris-aex.3.1] Print the provider first in the --verbose line

**Worktree:** `.worktrees/verbose-provider/app` (branch `change/verbose-provider`)
**Commit message:** `iris-aex.3.1 verbose-provider: print the provider first in the --verbose line`

**Files:**
- Modify: `iris/llm_hello.py:36-42` (the verbose `print`)
- Test: `tests/test_llm_hello.py` (`test_verbose_line`, new `test_verbose_line_names_claude`)
- Modify: `README.md:66` (comment of the `--verbose` example)

**Interfaces:**
- Consumes: `Settings.provider: str` (`iris/config.py`), `gateway.register_provider(name, factory)`, fixtures `registry_snapshot`, `claude_client` (in `tests/test_llm_hello.py`), `FakeProvider` (`tests/fakes.py`).
- Produces: nothing new.

- [ ] **Step 1: Write the failing tests**

`test_verbose_line` no longer uses the `fake_provider` fixture (which selects `fake`): it registers a `FakeProvider` under `openai` with `register_provider("openai", lambda settings: fake)` inside `registry_snapshot`, leaves `IRIS_PROVIDER` unset, runs `main(["--verbose", "Chi sei?"])`, and asserts:

```python
assert captured.out == "Ciao\n"
assert captured.err == "[provider=openai model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]\n"
```

New `test_verbose_line_names_claude(claude_client, capsys)`: `main(["--verbose", "Chi sei?"]) == 0` and

```python
assert capsys.readouterr().err.startswith("[provider=anthropic model=claude-opus-5-5 ")
```

- [ ] **Step 2: Run them to verify they fail**

Run: `.venv/bin/python -m pytest -q tests/test_llm_hello.py -k "verbose_line"`
Expected: 2 failed (lines start with `[model=`).

- [ ] **Step 3: Implement**

In `iris/llm_hello.py`, the verbose line starts with `f"[provider={settings.provider} model={settings.model} ..."`; the rest of the line unchanged.

- [ ] **Step 4: Update README**

`README.md:66`: the comment becomes `# provider, model, identity and tokens on stderr`.

- [ ] **Step 5: Run the whole suite**

Run: `.venv/bin/python -m pytest -q`
Expected: all green (141 passed, 4 deselected).

- [ ] **Step 6: Commit**

```bash
git add iris/llm_hello.py tests/test_llm_hello.py README.md
git commit -m "iris-aex.3.1 verbose-provider: print the provider first in the --verbose line"
```
