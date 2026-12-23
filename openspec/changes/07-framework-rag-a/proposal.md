# Proposal

## Why

The next steps (files, skills, background jobs) build on a framework's agent. The hand-written cycle has to give way to it without the person or the code that reads an `AgentRun` noticing, and the evaluation suite now exists to prove it. Source: `materiali/L14-materiali/spec-07_framework_rag.md` (R1–R3; AC1, AC2, AC17, AC18), first of three slices.

## What Changes

- `iris/harness/agent.py`: `build_agent` and `Agent.invoke` on LangChain's `create_agent`; `AgentLoop.run` keeps its signature and delegates to it (ADR-0014).
- The suite is run and its report recorded before and after the migration.
- LangChain and LangGraph at exact versions; their outside tracing always off.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `agent-loop`: the framework behind the loop, order of the effects, no outside tracing

## Impact

- Code repo `app` only. `AgentRun`, `StopReason`, `AgentLoop`, `LLMProvider`, registry, gate, context and budget do not change; no command changes.
- Out of scope: documents (`07-framework-rag-b`), memory by meaning and web search (`07-framework-rag-c`), deepagents, streaming.
