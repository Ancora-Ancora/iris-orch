# Proposal

## Why

Since ADR-0003, IRIS can run on more than one **Provider**, but the `--verbose` line names only the model: a run on Claude and a run on OpenAI are told apart only by the model name, and a **Live run** records its provider through the pytest id rather than from what IRIS printed. The cli spec fixes the line's format, so the fix found in the final review of `anthropic-provider` (issue `iris-4ub`) was escalated out of the hotfix path into this change. It is slice 3 of the roadmap `docs/roadmap/iris.md` (epic `iris-aex.3`), our own slice with no course spec behind it.

## What Changes

- The `--verbose` line gains a leading `provider=<name>` field: `[provider=<name> model=<model> identity=<file> tokens in=<n> out=<n> finish=<reason>]`.
- `<name>` is the provider name as selected by configuration (`IRIS_PROVIDER`, default `openai`), the same name the provider registry uses and the one written in the Provider column of `iris-app/docs/live-runs.md`.
- Nothing else in the line changes: the other keys, their order, one line on standard error after the answer, standard output holding only the answer.
- The README's description of `--verbose` names the provider too.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cli`: the requirement "Command-line options" describes the `--verbose` line with the leading `provider=` field, and its scenario "Verbose line" expects `[provider=openai model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]`.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- Code: `iris/llm_hello.py` (the verbose line), `tests/test_llm_hello.py` (expected lines), `README.md` (the `--verbose` description).
- Fixed course contracts unchanged: `iris/llm_hello.py` keeps its role and options; only the text of the optional verbose line grows by one field.
- No new dependency, no configuration change.
- Closes issue `iris-4ub`, attached to this change's epic at `/mra-track`.
