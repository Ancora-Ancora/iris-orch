# Tasks

## 1. app: provider in the verbose line

- [x] 1.1 [app] In `iris/llm_hello.py`, print `provider=<settings.provider>` as the first field of the `--verbose` line (rest unchanged); update `tests/test_llm_hello.py`: `test_verbose_line` registers the fake under `openai` with `IRIS_PROVIDER` unset and expects `[provider=openai model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]`, a new test on the fake Claude client fixture expects the line to start with `[provider=anthropic model=claude-opus-5-5 `, and the override tests stay green; update the `--verbose` description in `README.md` to name the provider; verify with `.venv/bin/python -m pytest -q` (all green)
  Covers: Command-line options / Verbose line
  Covers: Command-line options / Verbose line names the selected provider
  Covers: Command-line options / Model override
  Covers: Command-line options / Identity override
