# Proposal

## Why

IRIS answers in free text, which no other code can rely on. This change makes it produce validated domain data and correct itself when an answer does not match the declared shape, and adds the controlled archive the next step's tools will act on. It is slice 4 of `docs/roadmap/iris.md` (epic `iris-aex.4`), from the course spec `materiali/L8-materiali/spec-01_structured_output.md` (R1–R6, AC1–AC6), and adopts Pydantic v2 per ADR-0004 in the single `iris` package of ADR-0001.

## What Changes

- Domain data gets a declared, strict shape: notes, reminders, **Contacts** and the agent's answer (a message, its **Proposed actions**, whether approval is needed). Every field is mandatory, unknown fields are refused, dates carry their UTC offset.
- The model's text is converted into that shape or into a descriptive error, never an unhandled exception. The only tolerance is one Markdown code block around the JSON.
- A failed **Attempt** is followed by another that carries the wrong answer and its error, up to a configurable total (2 by default); then the failure reaches the caller with the history of the attempts.
- A **Mock store**, local and in memory, offers read and write operations on notes, reminders and contacts from a known initial state, always with the same results.
- Three new commands: `python -m iris.structured_hello` (a real question, a validated answer), `python -m iris.demo_recupero` (the correction loop without a key) and `python -m iris.mock_backend` (the determinism check without a key).
- Two **Live runs** per provider: a normal request, and a forced correction in which the first answer is a malformed one we supply.
- `pydantic` v2 becomes a declared runtime dependency.

Out of scope: exercise 2 of the lesson (a data type of our own); tools and any execution of a proposed action; the orchestration loop; persistence between sessions; real integrations; the vendors' native structured output; changing or deleting stored data.

## Capabilities

### New Capabilities

- `structured-output`: domain shapes, strict validation of the model's text, the correction loop with its limit, history and log, and the keyless demo of it.
- `mock-store`: the deterministic local archive of notes, reminders and contacts, and its determinism check.

### Modified Capabilities

- `cli`: new requirements for the `structured_hello` command (added; the existing `llm_hello` requirements are unchanged).

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/schemas/domain.py`, `iris/harness/output_parser.py`, `iris/mock_backend/` (`store.py`, `seed.py`, `__main__.py`), `iris/structured_hello.py`, `iris/demo_recupero.py`, and their tests.
- Course contracts introduced and from now on fixed: `Note`, `Reminder`, `Contact`, `AgentResponse`; `parse(raw, schema)`, `parse_with_retry(provider, messages, schema, max_attempts=2)`, `OutputValidationError`; `iris/mock_backend/store.py` and `seed.py`.
- Unchanged: the Gateway, both Providers, the Canonical response, `iris/llm_hello.py`, `SOUL.md`, the configuration settings.
- Dependencies: `pydantic>=2.12,<3` in `pyproject.toml` and `requirements.txt` (already installed by both vendor libraries); the dependency rule in `iris-app/CLAUDE.md` and `README.md` is updated (ADR-0004).
- Live runs need credentials that are not available today: they are written now, run on request, and do not block the archive.
