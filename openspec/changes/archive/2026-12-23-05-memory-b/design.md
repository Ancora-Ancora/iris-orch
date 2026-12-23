# Design

## Context

`ContextManager` keeps finished Runs, the state of compaction and the Archive in memory. `LiveConversation` holds one `_Conversation`, replaced whole by a new one; the page polls its state. `Database` (ADR-0010) holds the file. Decisions: ADR-0011, `GLOSSARY.md` (Checkpoint).

## Goals / Non-Goals

**Goals:** AC8 and the rest of AC7; the course's signatures unchanged; the person finds again everything they saw, IRIS what it had in Context.

**Non-Goals:** deleting, renaming, searching; saving an unfinished Run.

## Decisions

1. **`SessionState.messages` is what the next request would hold**, without identity and Profile: excerpts, summaries and Protected marks as they stand (the rules of the context, as the course asks). Taken up again, they are the start of the transcript, so budget and compaction apply unchanged, also with a smaller budget.
2. **What the person saw is saved beside it**, as the exchanges of the page in JSON (`record`): the messages of the Context may be summarised and do not say why a Run stopped. The `StateManager` does not read it.
3. **The Archive is saved whole**, not only what the messages name: a summary names an archived text, which names others.
4. **References are read from the first line of a summary or Handoff**, which only the harness writes there: every message of the person starts with the date. `SessionState` needs no field for them.
5. **`save(state)` is the course's; the commands use `write(Checkpoint)`**, which adds the Archive, the title and the record in the same transaction. `read(session_id)` gives the four back.
6. **The page saves before it shows the end of the Run**, so that who sees the answer can close IRIS. A failure is shown, and the next Run saves again.
7. **A Conversation taken up again keeps its id**: the same for the page and the file. What it wrote in the store is listed as its own, not as earlier.
8. **Confirmation only when something would be lost**: a Run in progress, or a Conversation that could not be saved.

## UI

preview: sketch accepted by delegation (the user asked to go on without questions; shown in the report).

```
 IRIS                 |  Ricordami di chiamare il dentista
 + Nuova conversazione|
 ...                  |   (the whole Conversation, as it was)
 Conversazioni        |
 > Ricordami di chia… |   <- the open one, always first
   Scrivi a Marta ch… |   <- saved ones, the latest first
   Cerca una ricetta… |
 (none: "Nessuna conversazione salvata: la prima comincia scrivendo a IRIS.")
```

- Confirmation: `Lasciare questa conversazione? IRIS sta ancora lavorando all'ultima richiesta, che andrà persa.` or `Non sono riuscita a salvarla: i messaggi andranno persi.`
- Notice above the box when saving failed: `Non riesco a salvare questa conversazione. Riproverò alla prossima risposta.`

## Module design

### state_manager

`iris/harness/state_manager.py`: `StateManager(db, user_id="local")` with the course's `for_user`, `load`, `save`, plus `archive(session_id)`, `read`, `write` and `saved(limit)`. Callers: the chat, the live Conversation, the demo. It hides SQL, the JSON of messages, the Owner filter and that a Checkpoint is replaced whole.

### context_manager

`resume(messages, runs)` before the first request, `conversation()` for the messages to save. Nobody else sees the state of compaction.

## Risks / Trade-offs

- [After a resume, the messages no longer tell what a compaction summarised] → a Handoff lists the actions from the Runs of the saved record, not from the messages.
- [Two programs go on with the same Conversation] → a write names the Checkpoint it replaces and is refused when another came meanwhile (`Changed`); nothing is merged and nothing is lost.
- [A Conversation of many large results makes a large row] → local file, one row replaced for each answer.
