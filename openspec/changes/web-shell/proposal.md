# Proposal

## Why

The page shows one Conversation beside a column of what came of it, and has no place for the features the next lessons bring. The course's reference screen (`docs/prototypes/web-shell/reference-home-desktop.png`) has one: a side menu with every feature of the finished product. This change gives the page that look and menu now, so that each later slice only turns on its own entries. It is slice 11 of `docs/roadmap/iris.md` (epic `iris-aex.11`), a slice of our own with no course spec, after `web-approval`. Its decisions come from the grill of 2026-12-23, delegated by the user, and from `docs/prototypes/web-shell.md`; ADR-0008 and ADR-0009 hold unchanged.

## What Changes

- A side menu with the entries, groups and order of the reference screen. `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita` and `Tema` work; the others, and `Allega` in the box, are visible, dimmed and not yet available.
- Four views in the one page: the Conversation, `In attesa`, `Archivio` (the **Records**: reminders and notes) and `Posta in uscita` (the Outbox). Each has its own address, so the browser's Back works.
- **BREAKING** The right column goes away, with its sheet and bar on a phone: messages move to `Posta in uscita`, reminders and notes to `Archivio`, `Aspetta te` to `In attesa`. Failed calls that are neither a message, a note nor a reminder are told only by their steps.
- A Pending call is still decided only in the thread; the second in which it cannot be answered also starts when the menu stops covering it or the person comes back to the Conversation.
- A light and a dark theme, or the one of the system (default). The theme and the closed menu are kept in the browser, and nothing else is.
- A new Conversation asks for no confirmation when the open one is empty.
- The look of the reference: its colours, the system's font in place of the bundled one, `Invia` in place of `Chiedi`, the first request as title.
- The sentences about the Context's Archive no longer say `archivio`, which is now the name of a page.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `web-app`: the menu, the views and the theme are added; the column is removed; the requirements that named the column or its sheet are rewritten on the menu and the views.

## Impact

- Repo `app` only: `iris/web/view.py`, `iris/web/texts.py`, `iris/web/static/` (`index.html`, `style.css`, `app.js`, new `shell.js` and `theme.js`; the font files go), their tests, `README.md`, `CLAUDE.md`. `iris/web/server.py`, `iris/live_conversation.py` and the harness do not change.
- The state of `GET /api/conversation` changes shape (`column` becomes `waiting`, `records` and `outbox`); only the page reads it.
- No new dependency.
