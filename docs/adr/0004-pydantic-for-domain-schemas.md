---
status: accepted
---

# Pydantic v2 for domain schemas, as the course contracts require

The contracts of `materiali/L8-materiali/spec-01_structured_output.md` declare every schema as a Pydantic class (`parse(raw, schema)`, `parse_with_retry(...) -> BaseModel`), while our constraints allowed only `openai`, `anthropic` and `pytest`, and `iris-orch/CLAUDE.md` excluded pydantic by name. From `01-structured-output` on, `pydantic` (v2) is an allowed runtime dependency of `iris-orch`, used for domain schemas and output validation.

## Considered Options

- **A hand-written validator**: keeps the dependency list short, but breaks the fixed course contract ("`schema` is a Pydantic class") and adds a large piece of code every later step would have to maintain.

## Consequences

- "By hand first, frameworks later" still holds: Pydantic is a validation library, not an agent framework; no agent framework enters before a course spec asks for one.
- The vendor SDKs (`openai`, `anthropic`) already depend on Pydantic, so the installed set barely changes; it becomes a direct, declared dependency.
- `iris-orch/CLAUDE.md` and `pyproject.toml` are updated by the `01-structured-output` change, not before.
