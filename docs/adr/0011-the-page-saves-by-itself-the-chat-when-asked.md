---
status: accepted
---

# The page saves every Conversation by itself, the chat when asked

The course asks for an explicit checkpoint, saved in its chat with a command. The product's reference screen says instead `Nessuna conversazione salvata: la prima comincia scrivendo a IRIS`: whoever writes in the page expects to find the Conversation again. So `iris.web` saves the open Conversation after each finished Run and lists the saved ones in the menu, while `iris.chat` saves only with `/save <name>` and takes one up again only with `--resume`. Both use the same `StateManager` and the same file (ADR-0010), and a new Conversation never receives anything of a saved one.

## Considered Options

- **A button `Salva` in the page**: nothing on disk without a decision, but the first forgotten click loses the Conversation, and the reference screen has no such button.
- **Saving at each Turn**: a Run cut in the middle could be taken up again, but it would hold calls without an outcome, which no request may contain.

## Consequences

- Everything written in the page stays on the computer, in clear, until the file is deleted: deleting one Conversation waits for `11-security`, with forgetting.
- A request whose Run did not finish is not saved.
- Two programs that go on with the same Conversation do not merge, and neither erases the other: the page goes on as a new Conversation, the chat asks for a new name.
