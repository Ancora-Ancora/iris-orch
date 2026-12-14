# Proposal

## Why

IRIS does not exist yet: this first step makes it answer one question through a language model, with an **Identity** of its own loaded from a versioned file and the model vendor isolated behind the **Gateway**, so that replacing the vendor never means rewriting the project. It is the first slice of the roadmap `docs/roadmap/iris.md` and implements the course spec `materiali/L7-materiali/spec-00_first_contact.md` (R1–R6, AC1–AC6), within the product spec `docs/product/iris.md` (capability 1, success criterion CS1). Per ADR-0001 it starts the one `iris` package that every later slice extends in place. At the end IRIS still does not decide, remember, act or verify: one request, one answer, deliberately.

## What Changes

- New `iris` Python package in `iris-app`, laid out on the course's fixed contracts: `iris/harness/gateway.py` (`LLMProvider`, `complete(messages, tools=None) -> LLMResponse`), `iris/schemas/llm.py` (`LLMResponse`, `ToolCall`, `Usage`), `iris/harness/prompt_loader.py` (`load_system_prompt`), `iris/llm_hello.py` (minimal entry point), `SOUL.md` (identity).
- A **Provider** for OpenAI (Responses API) behind the Gateway, chosen through a provider factory, so the calling code never names a vendor.
- A **Canonical response**: content, tool calls (always empty in this step), token usage and a common finish-reason vocabulary (`stop`, `length`, `tool_calls`, `content_filter`, `other`).
- Our personal-mode `SOUL.md` in English (replies in Italian), with a "what you cannot do yet" section; two test identities declaring the markers `PERSONALE` and `UFFICIO` (AC5).
- Configuration outside the code: environment variables and a git-ignored `.env` (hand-parsed: no dependency beyond `openai` and `pytest`), with `.env.example` versioned.
- Command line: `python -m iris.llm_hello [--verbose] [--model M] [--identity PATH] "question"`, covering the course exercises.
- Network-free test suite (simulated provider) and separate **Live runs** for AC1 and AC5, whose outcome is always recorded in `iris-app/docs/live-runs.md`.
- Package setup (`pyproject.toml`, `requirements.txt`), README with the requirement map, commands in `iris-app/CLAUDE.md`.

## Capabilities

### New Capabilities

- `llm-gateway`: the Gateway interface, the Canonical response and its normalization, provider selection, and the OpenAI Provider.
- `identity`: the identity file, its loading into the system prompt of every conversation, and its observable effect.
- `configuration`: credentials, model, identity and provider settings read from the environment and `.env`, never from the code or the repository.
- `cli`: the minimal command-line entry point that asks one question and prints the answer.

### Modified Capabilities

None (first change of the project).

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- Dependencies: `openai` (runtime), `pytest` (tests); nothing else, and no agent framework.
- Greenfield: no existing code is changed.
- Orchestrator: `docs/product/iris.md` and `GLOSSARY.md` already written by `/mra-grill`.
