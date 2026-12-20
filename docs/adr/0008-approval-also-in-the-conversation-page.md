---
status: accepted
---

# A critical call may also be approved in the page of the Conversation

ADR-0006 lets only a person at a terminal approve a critical call, because the terminal was the only place where we knew that somebody had seen it. The web app brings a second one: a person may approve in the page of the Conversation, on the same real effect (full name, channel, address, whole text) computed by the program. Everything else of ADR-0006 holds: the call is resolved before anybody is asked, one yes approves only the call shown, no option approves automatically, and every doubt is a denial, a stopped server, a new Conversation or an answer to a question no longer open included. Closing or reloading the page is not a doubt: the server holds the Conversation, so the question waits, with nothing sent, until a page shows it again and the person answers. The server accepts an answer only from its own page: another site open in the same browser must not be able to approve.

This amends the "only at a terminal" part of ADR-0006. The terminal commands keep their rule.

## Considered Options

- **The page shows the call, the terminal approves it**: no rule changes, but the person moves between two windows and the Approval in the thread, chosen in `docs/prototypes/conversation-screen.md`, is lost.
- **Critical calls always denied in the web app**: simplest, but IRIS could not send anything from there.

## Consequences

- The server is a security boundary even on the person's own computer: the check on where a request comes from lives in code and has its own tests.
- Deferred work, with neither a terminal nor an open page, still cannot perform critical actions.
