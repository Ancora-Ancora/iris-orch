# Project Instructions for AI Agents

This file provides instructions and context for AI coding agents working on this project.

<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:1105d646 -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/core-concepts/sync-concepts.md for details and anti-patterns.

## Agent Context Profiles

The managed Beads block is task-tracking guidance, not permission to override repository, user, or orchestrator instructions.

- **Conservative (default)**: Use `bd` for task tracking. Do not run git commits, git pushes, or Dolt remote sync unless explicitly asked. At handoff, report changed files, validation, and suggested next commands.
- **Minimal**: Keep tool instruction files as pointers to `bd prime`; use the same conservative git policy unless active instructions say otherwise.
- **Team-maintainer**: Only when the repository explicitly opts in, agents may close beads, run quality gates, commit, and push as part of session close. A current "do not commit" or "do not push" instruction still wins.

## Session Completion

This protocol applies when ending a Beads implementation workflow. It is subordinate to explicit user, repository, and orchestrator instructions.

1. **File issues for remaining work** - Create beads for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **Handle git/sync by active profile**:
   ```bash
   # Conservative/minimal/default: report status and proposed commands; wait for approval.
   git status

   # Team-maintainer opt-in only, unless current instructions forbid it:
   git pull --rebase
   git push
   git status
   ```
5. **Hand off** - Summarize changes, validation, issue status, and any blocked sync/commit/push step

**Critical rules:**
- Explicit user or orchestrator instructions override this Beads block.
- Do not commit or push without clear authority from the active profile or the current user request.
- If a required sync or push is blocked, stop and report the exact command and error.
<!-- END BEADS INTEGRATION -->


## Project

IRIS is a personal and office agentic assistant, built one step at a time following a course.
The product spec is `materiali/L7-materiali/specifica-iris.md`; each course step has an executable
spec (`materiali/<lesson>/spec-NN_*.md`) that becomes one OpenSpec change, a slice of the IRIS
roadmap initiative.

## Course materials

- `materiali/` is local only and git-ignored: never commit it, never copy it into a repo.
- The course specs (`spec-NN_*.md`, `specifica-iris.md`, `esercitazioni.md`) are inputs for
  `/mra-grill` and `/mra-propose`: read them freely.
- Reference solutions (e.g. `materiali/L7-materiali/00_first_contact/`) must NOT be read, searched
  or copied before `/mra-verify` of the matching change has passed. Afterwards they may be read only
  to compare against our implementation, and differences are reported, not silently copied.
- Contracts declared in a course spec (signatures in its *Contratti* section) are fixed: later
  steps build on them.

## Build & Test

Code lives in the `app` repo (`iris-app/`, Python). Commands are recorded there once the first
change sets up the package (e.g. `python -m pytest -q`). Tests never hit the network; live model
runs are separate and their outcome is recorded.

## Architecture Overview

Orchestrator (this repo: OpenSpec specs, ADRs, glossary, roadmap, beads) plus one code repo,
`iris-app` (see `mra-flow.toml`).

@.mra-flow/CLAUDE.md
