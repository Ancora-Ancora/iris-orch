# Proposal

## Why

IRIS can only answer: it cannot save a note, set a reminder or write to someone. This change lets it act through declared **Tools**, each with a **Risk level**, and makes sure nothing **critical** happens without a person's **Approval**. It is slice 5 of `docs/roadmap/iris.md` (epic `iris-aex.5`), from the course spec `materiali/L9-materiali/spec-02_tools_approval.md` (R1–R7, AC1–AC6), per ADR-0005 (`jsonschema` for tool arguments) and ADR-0006 (approval of the resolved call, by a person at a terminal).

## What Changes

- Tools are declared with name, description, accepted arguments and Risk level, collected in a registry, offered to the model and run by the program. Every call has an outcome in one uniform shape; a failure is an outcome, never an exception.
- Five tools: `recall` (a declared placeholder, always empty), `search_web` (simulated), `save_note`, `set_reminder`, `send_message` (critical, into a simulated **Outbox**).
- A critical call is resolved first (arguments valid, one recipient found), shown with its real effect, and run only on an explicit yes at a terminal. Otherwise its outcome is a **Denial** and IRIS says the action did not happen.
- One **Turn**: one request with the tools, the calls run or denied in order (at most 8), one request without tools for the answer. No loop.
- Both Providers translate tools, tool calls and outcomes. The OpenAI Provider reports a truncated answer as `length` even when it holds tool calls; a truncated answer runs no tool.
- Two commands: `python -m iris.tools_hello` (real use) and `python -m iris.demo_strumenti` (no key, no network).
- One rule for text and JSON from the model, for tool arguments and for the existing validation alike: invisible characters refused (`iris-mjt`), duplicate JSON keys refused (`iris-h7e`), errors limited to 10 problems of 200 characters (`iris-6q6`).
- `SOUL.md` says IRIS acts only through the tools offered to it, and never claims what an outcome does not confirm.

Out of scope: the orchestration loop; a real memory behind `recall`; real search and real sending; persistence between runs; granular permissions and defence from prompt injection; approval away from a terminal; exercise 2 of the lesson (a tool of our own), until credentials let its description be tried on a real model.

## Capabilities

### New Capabilities

- `tools`: declaration, registry, argument checks, uniform outcomes, the five tools and the single Turn that uses them.
- `approval`: which calls need a person's yes, what the person sees, which answers approve, and what a Denial means.

### Modified Capabilities

- `structured-output`: visible text, invisible characters, duplicate keys, limit on errors.
- `llm-gateway`: tools in requests and answers, outcomes in the conversation, truncated answers with tool calls.
- `mock-store`: the Outbox.
- `identity`: the personal-mode identity with tools.
- `cli`: the two new commands (the existing commands are unchanged).

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/schemas/tools.py`, `iris/schemas/text.py`, `iris/harness/problems.py`, `iris/harness/tool_turn.py`, `iris/harness/now.py`, `iris/tools/`, `iris/gates/approval.py`, `iris/mock_backend/search.py`, `iris/tools_hello.py`, `iris/demo_strumenti.py`, and their tests.
- Changed code: `iris/schemas/domain.py`, `iris/harness/output_parser.py`, both Providers, `iris/mock_backend/store.py`, `iris/structured_hello.py` (date line moved to a shared module, same output), `SOUL.md`.
- Course contracts introduced and from now on fixed: `RiskLevel`, `ToolSpec`, `ToolResult`; `ToolRegistry.register`, `specs`, `execute`; `ApprovalGate.requires_approval`, `request`. The existing ones keep their signatures.
- Dependencies: `jsonschema` in `pyproject.toml` and `requirements.txt`; the dependency rule in `iris-app/CLAUDE.md` and `README.md` (ADR-0005).
- Issues closed by this change: `iris-h7e`, `iris-6q6`, `iris-mjt`.
- Live runs need credentials that are not available today: they are written now, run on request, and do not block the archive.
