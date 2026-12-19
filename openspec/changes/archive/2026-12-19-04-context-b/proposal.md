# Proposal

## Why

IRIS answers one request at a time and stops with an error as soon as a Context does not fit its budget. This change lets it hold a long Conversation: later Runs see earlier ones, the older part is compacted into a summary whose original stays readable in the Archive, and when even that is not enough IRIS goes on from a clean Context instead of stopping. It is slice 8 of `docs/roadmap/iris.md` (epic `iris-aex.8`), the second half of the course spec `materiali/L11-materiali/spec-04_context.md` (R3, R4, R8, R12, R13; AC1, AC2, AC3, AC4, AC7, AC10, AC11, AC15, AC16, AC17), plus our own chat command. The Run record stays as ADR-0007 fixes it, and critical calls are approved as ADR-0006 says.

## What Changes

- A Conversation of several Runs: each request sees the earlier requests, calls, outcomes and final answers as the person read them.
- Protected content, never compacted: the identity, the request in progress, the messages the person marks, and every Turn with a critical call performed or denied.
- Compaction, on by default: above 80% of the Context budget the older part becomes a summary written by the same model, the last 6 messages stay identical, and a call is never split from its outcomes. The replaced part is archived whole first. `IRIS_COMPACT_THRESHOLD` and `IRIS_KEEP_RECENT` change it; a threshold of 1 switches it off.
- Restart, when a Context is still over the budget: protected content, the goal and a Handoff whose facts come from the trace. The Run goes on.
- A failed summary changes nothing; over the budget, IRIS restarts with the facts alone.
- Measures also count compactions, Restarts and the tokens of the summaries, which stay out of the Run's usage and limits.
- `python -m iris.chat`: a Conversation at the terminal. `!` protects a message, `/context` shows the measures, `/exit` ends, `--budget` sets the Context budget.
- Warnings and Restarts are printed without options; measures and successful compactions are not. The sentence of the `cli` spec that says nothing is printed is corrected.
- A warning at start when the result threshold is above half the Context budget.
- `python -m iris.demo_contesto` without arguments compares 30 exchanges with compaction off and on; `ripartenza` shows a Restart. **BREAKING**: a missing scenario is no longer a usage error.
- `docs/context.md` in `iris-app`: what is protected and why, the table of measures, where the first fact is lost (exercise 2 of the lesson).
- `SOUL.md`: IRIS remembers this Conversation, not past ones, and can read its older parts from the Archive.

Out of scope: memory across Conversations and an Archive on disk; compaction decided by the model; archiving long messages of the person; resuming an interrupted Run; control characters in the answers of `llm_hello` and `structured_hello` (`iris-rt4`); any change to `tools_hello`, the gate or the Providers.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `context`: Conversations of several Runs, Protected content, Compaction, Restart and Handoff, and their measures.
- `agent-loop`: a Run stops for the budget only when a clean Context does not fit either.
- `configuration`: the two settings of compaction.
- `cli`: the chat command, what is printed about the Context, the new demo scenarios.
- `identity`: what IRIS says about its memory.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/harness/compaction.py`, `iris/chat.py`, `docs/context.md` and their tests.
- Changed code: `iris/harness/context_manager.py`, `iris/schemas/context.py`, `iris/config.py`, `iris/agent_hello.py`, `iris/demo_contesto.py`, `SOUL.md`. `iris/harness/loop.py` does not change.
- Course contracts completed and from now on fixed: `ContextManager.compact`, `.should_compact`, `.restart`, and `Handoff`.
- No new dependency.
- With compaction on, a long Run or Conversation sends requests of its own to the model, which cost tokens.
- Live runs need credentials that are not available today: they are written now, run on request, and do not block the archive of the change.
