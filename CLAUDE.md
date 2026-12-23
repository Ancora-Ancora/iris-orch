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
Our product spec is `docs/product/iris.md`: our own version (in English, with our decisions) of the
course's reference spec `materiali/L7-materiali/specifica-iris.md`. If a later lesson ships a
revised reference spec, the newest wins as reference, and the differences are reviewed with
`/mra-roadmap` and folded into `docs/product/iris.md`.

## Where specs live

- Course specs stay in `materiali/L<N>-materiali/` as the immutable source, in Italian: never
  edit them.
- Our version of each course spec lives in the orchestrator, in English: the change in
  `openspec/changes/<change-id>/` while it is in progress, then `openspec/specs/`.
- `openspec/specs/` is organised by capability (e.g. `llm-gateway`, `identity`, `configuration`,
  `cli`), never by lesson: a later spec that extends an existing capability is a delta (`MODIFIED`
  / `ADDED` requirements) on that capability, not a new spec folder.
- Every change's `proposal.md`, and its roadmap slice, cites the source course spec by path
  (e.g. `materiali/L7-materiali/spec-00_first_contact.md`); every scenario derived from a course
  acceptance criterion names it (e.g. `AC5`).
- Change ids follow the course spec: `spec-00_first_contact.md` → `00-first-contact`.
- Decisions taken while grilling go to `docs/adr/`, terms to `GLOSSARY.md`, the slice plan to
  `docs/roadmap/iris.md`. The identity file `SOUL.md` lives in `iris-app/`, versioned with the code.

## Course materials

The course arrives one lesson at a time. Each lesson is a folder `materiali/L<N>-materiali/`
(`L7-materiali` is the first) holding one or more executable specs `spec-NN_<name>.md`, each
usually with a reference solution folder `NN_<name>/` next to it, plus notebooks, exercises and a
handout.

- One spec `spec-NN_<name>.md` = one OpenSpec change = one slice of the IRIS roadmap initiative.
  `NN` gives the order; a spec's *Contesto* section names the state it requires, i.e. the slices
  it depends on. The one exception: a spec estimated XL is split by `/mra-roadmap` into
  `NN-<name>-a`, `NN-<name>-b`, ..., each citing the same source spec, with a Log line.
- When a new lesson folder appears, run `/mra-roadmap` (revise) to add its specs as slices before
  grilling any of them.
- `materiali/` is local only and git-ignored: never commit it, never copy it into a repo.
- The course specs (`spec-NN_*.md`, `specifica-iris.md`, `esercitazioni.md`, `LEGGIMI.md`) are
  inputs for `/mra-roadmap`, `/mra-grill` and `/mra-propose`: read them freely.
- Reference solutions (any `materiali/*/NN_<name>/` folder) must NOT be read, searched or copied
  before `/mra-verify` of the matching change has passed. Exclude them from searches over
  `materiali/` (e.g. grep only `*.md` at the lesson folder's top level). Afterwards they may be
  read only to compare against our implementation; differences are reported, not silently copied.
  A later step's solution also contains earlier steps' code: the rule applies to every solution
  whose change is not yet verified.
- **Course tests** (exception to the rule above, for this project only). The `tests/` folder inside
  a lesson's solution folder (`materiali/L<N>-materiali/NN_<name>/tests/`, L7 to L20) is used by
  the `/mra-verify` of the matching change: it may be read and run from that phase on, before
  verify has passed; the rest of the solution folder stays closed. A lesson folder that also holds
  the previous step's solution: use the one matching the lesson's own spec. In `/mra-verify`,
  after the repo's own suite:
  1. Run `tests/contratti/` (from L9 on) on our code. Copy its `test_*.py` unchanged to
     `.worktrees/course-tests/L<N>/contratti/` (git-ignored) and write our adapters in the
     `conftest.py` there, starting from the previous lesson's. Each bridge names the difference
     it covers. Never copy course tests into a code repo.
  2. The other `test_*.py` test the solution's internals: use them as a list of cases, and check
     that our suite covers each behaviour the spec asks for.
  3. Then do the tests asked by the lesson's `LEGGIMI.md` and `esercitazioni.md` with our own
     commands: every step that checks IRIS, its expected output and its checkpoints. Steps that
     need a key or cost money are live runs: ask the user first and record the outcome.
  A failure against the spec is a `verify` bug; a difference no spec fixes is only reported, in
  the epic's notes. A change with no course spec runs the contract tests of the last lesson
  already built, as a regression check.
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
