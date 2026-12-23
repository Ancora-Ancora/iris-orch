# How should the main screen of the IRIS web app present a Conversation?

- Verdict: variant D, that is the desk (B: the Conversation on the left, what came of it on the right) with the folding steps of A under each answer and the Approval in the thread.
- Why: the user chose it on the recommendation made from the three variants: it puts first what IRIS really did and what waits for the person, keeps every step one click away, and needs no extra tap to decide on a phone.
- Branch: app `prototype/conversation-screen` at `897b8c6` (run: `python3 iris/prototype_web/serve.py`; variants A, B, C and D with `?variant=`)
- Screens: `/` - the Conversation, each request with its answer and its folded steps; a pending critical call shows recipient, channel, address and whole text in the thread, with "send" and "do not send", and blocks new requests until decided
- Screens: `/`, right column (on a phone, a sheet opened from a bar above the composer) - messages, reminders and notes of the Conversation, what was not done, and a pointer to the pending Approval; each item leads to its request
- Screenshots: `docs/prototypes/conversation-screen/<n>-<screen>-<viewport>.png` (1 approval, 2 stopped by a limit, 3 long Conversation, 4 empty, 5 outcomes sheet)
- Recorded as: carried decision for `web-conversation` and `web-approval` (slices 9 and 10 of `docs/roadmap/iris.md`)

Not settled by this prototype, and settled since in `/mra-roadmap` unless noted:

- ADR-0006 lets a critical call be approved only at a terminal: ADR-0008 now allows it in the page too.
- The language of the interface: Italian in the page, English in the code and the commands.
- Real data, errors and waiting times: model and store are simulated (still open).

Replaced in part on 2026-12-23: from slice `web-shell` on, the page follows the course's reference screen (`docs/prototypes/web-shell/reference-home-desktop.png`), so the right column goes away; the folded steps and the Approval in the thread stay.
