# Design

## Context

See proposal.md for the why. The page is `iris/web/static/index.html` with `style.css` and one module, `app.js` (545 lines), which polls `GET /api/conversation` every second and draws the state in place. `iris/web/view.py` builds that state, with a `column` object. The Content-Security-Policy allows only files of the server (`script-src 'self'; style-src 'self'`): no inline script or style. ADR-0009: no build. ADR-0008: answers only in the page of the Conversation, on the real effect.

## Goals / Non-Goals

**Goals:**
- One place that knows the menu, the views, the drawer and the theme, with an interface later slices extend without touching it.
- The drawing of the thread and of a Pending call stays as it is: ids, one-second hold, focus rules.

**Non-Goals:**
- Routes of the server for the views, a menu decided by the server, any page for a feature that does not exist.
- Saved Conversations (slice 12) and a user name in the menu (slice 19).

## Decisions

**Views by URL fragment.** `#attesa`, `#archivio`, `#posta`, and none for the Conversation. The document never reloads, so the draft, the polling and the Run are untouched, and Back comes for free. Paths of the server were rejected: each change of view would reload the page and lose the draft.

**The markup declares, the shell discovers.** See Module design. An entry not yet available is a `<span>` with the sentence for assistive technology in a `.sr` element and a `title`: not a disabled button, which some screen readers skip and which has no tooltip in some browsers.

**State by view.** `page()` gives `waiting` (a list, of 0 or 1 entries), `records` (`reminders`, `notes`, `missed`) and `outbox` (`sent`, `missed`) in place of `column`. `missed` keeps the rule of today, split by Tool: `send_message` in the Outbox, `save_note` and `set_reminder` in the Records; for the other Tools the steps are enough. The summary of things done goes away with the bar.

**The hold.** `holdAnswers()` runs also when the drawer closes and when the Conversation view is shown again (`onUncover` of the shell), in place of the closing of the sheet. Crossing 760 px closes the drawer and holds the answers, as today for the sheet.

**Choosing an item** shows the Conversation view, then does what `goTo` does today. The thread is hidden in the other views, so its scroll position is put back when it returns: at the end if it was there, else where it was.

**Notices.** `IRIS non risponde` stands above every view; the refusals stay with the box. The two `role=status` regions stay outside the views.

**New Conversation.** With no exchanges, the entry only shows the Conversation; else the dialog of today, whose code does not change, and after the confirmation the Conversation view. The way back to a Conversation with requests is its own entry in the menu, where the saved ones will be from slice 12 on (found in the build: the prototype had only the browser's Back).

**Theme before the first drawing.** `theme.js` is a small classic script in the `<head>`, not a module, so it runs before the body is drawn. It sets `data-theme` (`light` or `dark`) on the root from `localStorage` or from the system, and follows the system while that is the choice. The colours are custom properties in two blocks of `style.css`. `localStorage` is read and written inside `try`: without it, the defaults.

**Look.** Colours, sizes and layout of the prototype; the dimmed text uses a colour of its own, not opacity, so that its contrast can be measured. Icons are inline `<svg>` in `index.html`, drawn for this page. The system's font replaces Schibsted Grotesk, and `fonts/` goes with its licence.

**Words.** `NOTICE_RESTARTED` becomes `Ho ricominciato con l'essenziale: il resto posso ancora rileggerlo.`; the steps of `read_archive` become `Ha riletto una parte messa da parte` and `Rilettura non riuscita`.

## Contract

N/A - no dependent repos touched.

## UI

- `/` the Conversation with the menu - roles: the person at the computer - states: empty with three examples, exchanges with folded steps, Run in progress, Pending call, stopped, server that does not answer, menu closed, light and dark - viewports: desktop, mobile
  preview: prototype docs/prototypes/web-shell.md
- `/#attesa` - roles: the person at the computer - states: nothing waits, one message waits - viewports: desktop, mobile
  preview: prototype docs/prototypes/web-shell.md
- `/#archivio` - roles: the person at the computer - states: empty, reminders and notes, not saved - viewports: desktop, mobile
  preview: prototype docs/prototypes/web-shell.md
- `/#posta` - roles: the person at the computer - states: empty, sent, not sent - viewports: desktop, mobile
  preview: prototype docs/prototypes/web-shell.md
- the menu as a drawer - roles: the person at the computer - states: closed, open, button marked while a call waits - viewports: mobile
  preview: prototype docs/prototypes/web-shell.md

## Module design

### shell

- **Interface**: `iris/web/static/shell.js` exports `openShell({ onShow, onUncover })`, called once, `showView(name)`, `currentView()`, `nameView(name, title)`, which changes the title of a view, and `markMenu(marked)`, which marks the button of the menu. A view is a `<section data-view="<name>" data-title="...">` in `<main>`; an available entry is an `<a href="#<name>" data-entry="<name>">` in the menu. `onShow(name)` is called after a view is shown, the first included; `onUncover()` after the drawer closes or the Conversation is shown again. Invariants: exactly one view is visible; a fragment that names no section shows the Conversation, whose name is the empty string; the entry of the visible view has `aria-current="page"`. It throws nothing: without storage it uses the defaults. A later slice enables its entry by turning the `<span>` into an `<a>`, adding its `<section>`, and drawing it in `app.js`.
- **Seam**: the file `shell.js`; it knows nothing of Conversations, and `app.js` knows nothing of the drawer, the fragments or the storage. No adapters.
- **Rejected**: a registry in JavaScript that generates menu and views (`register({name, title, icon, draw})`): moves Italian words into the code, against the rule of `iris-app/CLAUDE.md`, and the page would be empty without the script. A menu sent by the server with its enabled entries: a new route and state for something that changes only with the code.
- **Callers**: slices 12 to 19, each for its own entries.

## Risks / Trade-offs

- [The static tests read the files as text and cannot see behaviour] → each task that adds behaviour is checked in a real browser with a Playwright script kept in `.worktrees/web-shell/qa-ui/`, and the scripts of `web-approval` are ported in verify.
- [A Pending call unseen because the person is on another view] → badge, marked button, title and announcement, all in every view.
- [Between tasks 1.1 and 2.2 the branch has a page that cannot draw the new state] → the branch is integrated whole.
