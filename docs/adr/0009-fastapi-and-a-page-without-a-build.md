---
status: accepted
---

# The web app is FastAPI in `iris-orch`, with a page that needs no build

The web app lives in the `iris` package, next to the agent loop it calls: a second repo would add a contract to keep aligned for one screen. Its server is FastAPI on uvicorn, two new runtime dependencies allowed from the first web slice on; FastAPI works with Pydantic, which we already use (ADR-0004), and is testable without a network. The page is plain HTML, CSS and JavaScript served by that same server: no Node, no bundler, no front-end framework.

"By hand first, frameworks later" still holds: it is about agent frameworks, and the loop stays ours.

## Considered Options

- **Python's standard library only**: no dependency, but routing, errors and live updates would be written by hand, right where the security checks of ADR-0008 sit.
- **React or similar**: worth it with many screens; for one it brings Node, a build and a second set of dependencies.

## Consequences

- A later course step may pick another web stack: the web layer stays thin, with no agent logic in it, so that only it would be redone.
- `iris-orch/CLAUDE.md` and `pyproject.toml` are updated by the first web slice, not before.
