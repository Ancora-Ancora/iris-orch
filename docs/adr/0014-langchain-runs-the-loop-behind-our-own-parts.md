---
status: accepted
---

# LangChain runs the loop, and reaches the model, the tools and the context only through our own parts

From `07-framework-rag-a` on, `create_agent` of LangChain replaces the hand-written cycle, as the course asks. `AgentLoop.run` stays the only way in and `AgentRun` the only way out. The framework decides when to ask again; everything else stays ours: its chat component is a bridge on `LLMProvider`, its tool calls go through `handle_calls` as one batch in the order proposed, and each request is the Context built by `ContextManager`.

The bridge keeps Claude working in the loop, which the amendment of ADR-0003 had given up. OpenAI is still needed for the embeddings.

## Considered Options

- **`langchain-openai` as the chat component**: the usual way, but a second translation of messages, errors and usage beside our Providers, and no Claude without a third.
- **The framework's own summarisation, approval and call limits**: less code of ours, but other rules than those specified and tested: groups never split, archive before summary, approval of the resolved call, one budget for summaries too.
- **The framework's checkpoint as the memory of the Conversation**: a second copy beside the saved Conversation (ADR-0011), which could disagree. A checkpointer, when one is given, holds the Run in progress only.

## Consequences

- LangChain, LangGraph and the packages of theirs that our module imports are installed at exact versions; an upgrade is a change of its own, proven by the suite.
- LangSmith comes with them and can send every request to an outside service when an environment variable asks for it: tracing is switched off in the code.
- The hand-written cycle leaves the code and stays in the git history.
