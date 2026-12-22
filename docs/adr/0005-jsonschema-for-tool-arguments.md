---
status: accepted
---

# `jsonschema` validates tool arguments

The contracts of `materiali/L9-materiali/spec-02_tools_approval.md` declare `ToolSpec.parameters` as a JSON Schema (`dict`) and make the registry, which receives only that dict and a function, validate the arguments the model sends. Pydantic generates JSON Schema but does not validate data against one it is given, so from `02-tools-approval` on `jsonschema` is an allowed runtime dependency of `iris-orch`, used by the tool registry. Pydantic (ADR-0004) stays the tool for domain data.

## Considered Options

- **Parameters as Pydantic classes, with the schema derived from them**: no new dependency, but `register(spec, fn)` is a fixed signature that carries only the dict, so each tool would have to validate for itself and the registry could not guarantee it.
- **A hand-written validator for the keywords we use**: no new dependency, but more code to maintain, and any unhandled keyword would pass unchecked or have to be refused explicitly.

## Consequences

- The registry can validate any JSON Schema, including those of tools declared outside our code (MCP, later).
- "By hand first, frameworks later" still holds: this is a validation library, not an agent framework.
- It brings transitive dependencies, one of them compiled (`rpds-py`).
- `iris-orch/CLAUDE.md` and `pyproject.toml` are updated by the `02-tools-approval` change, not before.
