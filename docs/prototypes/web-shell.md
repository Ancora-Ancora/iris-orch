# How should the page's shell (menu, inner pages, theme, phone) look, following the course's reference screen?

- Verdict: variant A, that is the reference screen with the entries not yet available dimmed in their place and no tag beside them.
- Why: closest to the reference; variant B, a `presto` tag on each, puts thirteen tags in the menu and hides the badge of `In attesa` among them. Chosen by Claude on 2026-12-23, as the user had delegated the choices of this slice; the user can still correct it.
- Branch: app `prototype/web-shell` at `f36189e` (run: `python3 -m http.server 8790 -d iris/prototype_shell`; `?variant=A|B`, `&theme=system|light|dark`, `#c`, `#attesa`, `#archivio`, `#posta`)
- Screens: `/` - the Conversation: menu on the left, the first request as title, requests on the right as bubbles, answers and folded steps on the left, the Pending call in the thread, the box at the bottom
- Screens: `/#attesa` - the message that waits, leading to its question in the thread
- Screens: `/#archivio` - reminders, notes, and those not saved
- Screens: `/#posta` - messages sent and not sent
- Screens: on a phone, the menu is a drawer opened from the header
- Screenshots: `docs/prototypes/web-shell/<n>-<screen>-<viewport>.png` (1 home, 1b variant B, 2 conversation, 3 pending, 4 records, 5 outbox in the light theme, 6 conversation on a phone, 7 menu on a phone)
- Recorded as: carried decision for `web-shell`

To settle in the build: the dimmed text keeps a contrast of at least 4.5 to 1 (the prototype does not measure it).
