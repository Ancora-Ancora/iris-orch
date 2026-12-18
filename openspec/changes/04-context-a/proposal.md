# Proposal

## Why

The agent loop adds every answer and Tool outcome to the messages it sends, with no control: one huge result, or many Turns, can fill the model's window without anybody noticing. This change gives the Context of each request one owner, which keeps it within a Context budget, measures it, and moves oversized Tool results to an Archive the model can read in portions. It is slice 7 of `docs/roadmap/iris.md` (epic `iris-aex.7`), the first half of the course spec `materiali/L11-materiali/spec-04_context.md` (R1, R2, R5, R6, R7, R9, R10, R11; AC5, AC6, AC8, AC9, AC12, AC13, AC14). It keeps the Run record of ADR-0007 and the Approval of ADR-0006 as they are.

## What Changes

- One module builds the Context of every request of a Run from the identity, the person's request and the Turns recorded so far; the loop no longer accumulates messages.
- A stable prefix: the identity is identical in every request and comes before everything that changes. The current date and time move from the identity text to the first line of the person's message.
- A Context budget of 100 000 estimated tokens per request by default, Tool declarations included. When the Context does not fit, no request is sent and the Run stops as an error; after a Denial it stays denied, with the program's own answer. This is a chosen deviation from the course, which makes every insufficient budget an error.
- Tool results above 2 000 estimated tokens leave the Context: the whole text goes, once, to an Archive in memory, and an Excerpt with its reference and size takes its place. The trace of the Run still holds the whole result.
- A sixth Tool, `read_archive` (read-only), reads a portion of an archived text. It is offered by the agent loop only; `tools_hello` keeps its five Tools.
- Optional extra items in the Context, for the memory step to come: at most the first 5, the last ones dropped first when the budget is short. Nothing produces them yet.
- Measures of each request (estimated tokens, prefix reused from the previous request) and of the Run (peak, total), shown by `agent_hello` with `--verbose` and `--trace`.
- Characters a provider cannot send, in a Tool's result, are replaced instead of crashing the next request (`iris-87i`).
- `python -m iris.demo_contesto archivio|budget`: the Archive and the budget error, with a scripted model, no key, no network.

Out of scope: protected messages, compaction, restart from a clean Context, the 30-turn comparison (AC4 as a whole) and `iris.chat`, all in `04-context-b`; an Archive that outlives the command; a real tokenizer; any change to `tools_hello`, the gate or the Providers; the note in `iris-87i` about a preview that changes its arguments.

## Capabilities

### New Capabilities

- `context`: how the Context of a request is built, bounded and measured, and the Archive of what leaves it.

### Modified Capabilities

- `agent-loop`: earlier Turns reach the model through the built Context; what happens when it does not fit the budget.
- `tools`: the sixth Tool in the agent loop; results with characters that cannot be sent.
- `configuration`: the Context budget and the result threshold.
- `cli`: the date in the person's message, the measures in `agent_hello`, the new demo.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/schemas/context.py`, `iris/harness/tokens.py`, `iris/harness/context_archive.py`, `iris/harness/context_manager.py`, `iris/tools/read_archive.py`, `iris/demo_contesto.py` and their tests.
- Changed code: `iris/harness/loop.py` (its constructor takes the context manager instead of the system text), `iris/tools/registry.py`, `iris/tools/__init__.py`, `iris/config.py`, `iris/agent_hello.py`, `iris/demo_ciclo.py`.
- Course contracts introduced and from now on fixed: `ContextManager.build`, `Message`, `ContextPolicy`, `ContextBudgetExceeded`, `ContextArchive.save`, `ContextArchive.read`, `read_archive`. `compact`, `should_compact`, `restart` and `Handoff` come with `04-context-b`.
- No new dependency.
- Live runs need credentials that are not available today: they are written now, run on request, and do not block the archive of the change.
