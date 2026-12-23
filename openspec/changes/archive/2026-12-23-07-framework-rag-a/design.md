# Design

## Context

`AgentLoop` owns the cycle; limits are in `TurnController`, spending in `RunBudget`, messages in `ContextManager`, calls in `handle_calls`. About 980 lines of tests describe its behaviour through `AgentLoop.run`. A throwaway trial with `create_agent` of LangChain 1.7.1 (2026-12-23) showed: calls kept in order though the first arrived last, no request to the model when `before_model` jumps to the end, a last request without tools, `KeyboardInterrupt` passed on.

## Goals / Non-Goals

**Goals:** the same behaviour, proven by the tests of the loop left as they are and by the suite.

**Non-Goals:** using more of the framework than the cycle.

## Decisions

1. **`AgentLoop` keeps constructor and `run`**, and delegates to `Agent.invoke`. The tests of the loop are not edited: one that has to change is a difference to explain.
2. **One middleware holds the Run in progress.** `before_model`: limits and budget, or the last request after a denial. The bridge: the Context from `ContextManager.build`, then the budget again. `after_model`: the whole batch of calls with `handle_calls`, in order, in the thread of the caller, where Ctrl-C arrives also at the approval question. `wrap_tool_call`, which the framework starts from several threads, only hands over the result of its call.
3. **The chat component is a bridge**: a `BaseChatModel` that calls `LLMProvider.complete` with our messages. It returns the `LLMResponse` beside the framework's message, so usage and finish reason are not translated twice.
4. **Our exceptions are not the framework's**: `ProviderError`, `ContextBudgetExceeded` and `BudgetExhausted` end the Run with the reasons of today; no retry is added.
5. **A checkpointer, when one is given, holds the Run in progress; by default there is none**, since one in memory keeps every step whole and grows with the square of the Turns. The history of the Conversation stays in `ContextManager` and in the saved Conversations (ADR-0011).
6. **Tracing is off in the code**, around every invocation. The step limit of the framework is set above what `max_turns` allows, so that ours is the one that ends a Run.
7. **Exact versions** in `pyproject.toml`: `langchain==1.7.1`, `langgraph==1.3.6`, and the packages of theirs that `agent.py` imports.
8. **The reference report is written before the first change**, and a test compares the outcomes with a recorded table.

## Module design

### agent

`iris/harness/agent.py`: `build_agent(tools, system_prompt, checkpointer=None, *, provider, gate, context, ...) -> Agent`, `Agent.invoke(messages: list[Message]) -> AgentRun`. The three parameters of the course come first; ours are by keyword. Callers: `AgentLoop` only. It hides the framework: nothing else imports `langchain` or `langgraph`, so that deepagents can replace it in `09-deep-agent-skills`.

## Risks / Trade-offs

- [A tool run in a thread of the framework would not hear Ctrl-C at the approval question] → no tool runs there (decision 2).
- [The framework brings packages that change others, e.g. `websockets` and uvicorn] → the server says itself that it serves none.
- [Slower start of every command] → measured before and after; the framework is imported at the first Run.
- [A framework that changes fast] → exact versions, one module.
