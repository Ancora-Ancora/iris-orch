---
initiative: iris
title: IRIS, personal and office agentic assistant
status: active
epic: iris-aex
created: 2026-12-13
---

# IRIS, personal and office agentic assistant

## Destination

The whole IRIS product of `materiali/L7-materiali/specifica-iris.md` (our version: `docs/product/iris.md`) exists: the 14 capabilities of its section 4, with success criteria CS1–CS9 verified, built one course step at a time.

## Scope

- In: one slice per executable course spec (`materiali/L<N>-materiali/spec-NN_*.md`), in `NN` order; the code-touching parts of each lesson's exercises (`esercitazioni.md`), as open points of that lesson's slice; our own `SOUL.md` (personal mode), versioned in `iris-app/`; `docs/product/iris.md`, written by the `/mra-grill` of `00-first-contact`; our own slice `anthropic-provider` (Claude as an additional provider, ADR-0003), added by explicit revise; our own slice `verbose-provider` (the `--verbose` line names the provider, from issue `iris-4ub`), added by explicit revise; lesson L8 (`spec-01_structured_output.md`) as slice `01-structured-output`; lesson L9 (`spec-02_tools_approval.md`) as slice `02-tools-approval`; lesson L10 (`spec-03_agent_loop.md`) as slice `03-agent-loop`; lesson L11 (`spec-04_context.md`), estimated XL and split into slices `04-context-a` and `04-context-b`, the second with our own `iris.chat` command (the course's exercises use one, its spec does not ask for it); our own slices `web-conversation` and `web-approval` (a web app on the person's own computer with the Conversation screen), added by explicit revise.
- In, from the revision of 2026-12-23: lessons L12 to L20 (`spec-05` to `spec-13`), one slice per spec, a spec split where its grill says so (slices 12 to 28, except 19 and 23), and our own slices `knowledge-dates-citations` (19), `free-table-reading` (23) and `web-shell` (11), which gives the page the look and the menu of the course's reference screen; every later slice turns on its own menu entries.
- Out: what section 5 of the reference spec excludes (image generation, video processing, binding medical, legal or financial advice); features of our own the course does not ask for (only through an explicit revise, as a slice of their own); the reference solutions (comparison only, after `/mra-verify`); notebooks, Python refreshers and the handout (study material, not product).

## Actors and constraints

Actors: the daily user (the developer, in personal or professional mode); the builder (the developer with the agent); several online users, only from the "online" capability on (CS7: separate data). Until that slice IRIS is used by one person, and no slice prepares multi-user abstractions beyond what its course spec asks for (`spec-05` asks for per-user views of the memory).

Constraints binding every slice:

1. Python, in the one code repo `app` (`iris-app`).
2. OpenAI (Responses API) as reference provider and default, always behind `LLMProvider`; model chosen by configuration. Claude is an additional provider, selected by configuration (ADR-0003), up to `06-verification`: from `07-framework-rag` on the agent runs on OpenAI only, embeddings included.
3. Credentials outside the code and outside the repo.
4. By hand first, frameworks later: no agent framework until a course spec asks for one, and then behind the same contracts (CS9).
5. Memory and state in a format readable with a standard tool.
6. Tests never hit the network; live runs are separate and their outcome recorded, never retried until the first success.
7. The prompt is not a security boundary: defences live in tools, permissions and isolation.
8. The signatures in each course spec's *Contratti* are fixed; later slices extend them, never change them.
9. Every tool declares its level on the risk scale (read-only, side effect, critical) or is not registered; critical actions always need explicit human approval (CS2).
10. External dependencies only those the slice's spec allows; `anthropic` is allowed from `anthropic-provider` on, loaded only when that provider is selected; `pydantic` (v2) is allowed from `01-structured-output` on, for domain schemas and output validation (ADR-0004); `jsonschema` is allowed from `02-tools-approval` on, for tool arguments (ADR-0005). Context tokens are counted with our own documented, prudent estimate from the text's length, the same for both providers: no tokenizer library (from `04-context-a` on).
11. The web app (slices 9 and 10) serves one person on this computer only (it keeps nothing once closed, until `05-memory-a`; ADR-0010 from there on): reaching it from a phone or another computer waits for the "online" capability. It behaves as `iris.chat`, with the same loop, limits and simulated tools, and the web layer holds no agent logic. What the person reads in the page is Italian, gathered in one place; code, tests, docs and the terminal commands stay in English. `fastapi` and `uvicorn` are allowed from `web-conversation` on (ADR-0009).
12. The page follows the course's reference screen (`docs/prototypes/web-shell/reference-home-desktop.png`): it shows every feature of the finished product. From `web-shell` on the menu is complete; entries whose feature does not exist yet are visible but disabled, and the slice that builds a feature enables its entry.

No deadline: the course sets the pace, one lesson at a time.

## Decisions

- ADR-0001 One evolving `iris` package, not one package per course step: one package extended in place, git history instead of per-step folders.
- ADR-0002 `LLMResponse` built positionally in the contract's field order, with no defaults.
- ADR-0003 Claude is an additional Provider; OpenAI stays the default and the course reference.
- ADR-0004 Pydantic v2 for domain schemas, as the course contracts require (from `01-structured-output` on).
- ADR-0005 `jsonschema` validates tool arguments against `ToolSpec.parameters` (from `02-tools-approval` on).
- ADR-0006 A critical call is approved only by a person, on what will actually happen (amended by ADR-0008).
- ADR-0007 A run records three fields beyond the course contract.
- ADR-0008 A critical call may also be approved in the page of the Conversation.
- ADR-0009 The web app is FastAPI in `iris-app`, with a page that needs no build.
- ADR-0010 What IRIS keeps across Conversations is in one local SQLite file, each row with its owner.
- ADR-0014 LangChain runs the loop, and reaches the model, the tools and the context only through our own parts.
- ADR-0015 Documents are indexed in a local Chroma, with embeddings asked of OpenAI.
- ADR-0016 The web is searched through OpenAI, only when the configuration asks for it.
- Reference screen (2026-12-23): it replaces the two-column desk of `docs/prototypes/conversation-screen.md` from `web-shell` on; the folded steps and the Approval in the thread stay.
- Glossary: **Identity**, **Mode**, **Gateway**, **Provider**, **Canonical response**, **Live run**.

## Slicing rule

One course spec = one slice = one change; change id from the spec name (`spec-00_first_contact.md` → `00-first-contact`), order from `NN`, dependencies from the spec's *Contesto*. Every slice ships alone: its spec's ACs verified and the network-free tests green. A spec estimated XL is split into `NN-<name>-a`, `NN-<name>-b`, each citing the same source spec, with a Log line. Exception (user decision, 2026-12-23): `spec-05` to `spec-13` enter as one slice each even when XL; the `/mra-grill` of each slice opens by deciding with the user whether to split it, starting from the split candidate in its open points, and a split goes through `/mra-roadmap`. Slices of our own only through an explicit revise. The *Contract* column (interfaces between repos) is always `no` while there is one code repo; the course contracts are tracked inside each slice.

## Size scale

| Size | Hours | Meaning |
|---|---|---|
| S | 2–4 | one repo, no contract change, no new screen |
| M | 4–8 | one or two repos, or one or two new screens, or a small optional contract addition |
| L | 8–14 | several repos with a contract change, or a new pattern (lists, upload, role-scoped editing), or a new capability |
| XL | > 14 | too large for one change: split it |

## Slices

| # | Change id | Goal | Repos | Contract | Depends on | UI preview | Size | Estimate (h) | Confidence | Revised (h) | Status | Epic | Start (UTC) | End (UTC) | Actual (h) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 00-first-contact | IRIS answers one question via an LLM, with an identity loaded from SOUL.md and the provider isolated behind LLMProvider | app | no | – | – | L | 8–14 | medium | 9–13 | done | iris-aex.1 | 2026-12-13 18:23 | 2026-12-14 16:11 | 1.2 |
| 2 | anthropic-provider | IRIS can run on Claude: an Anthropic Provider behind LLMProvider, selected by IRIS_PROVIDER; AC1/AC5 of 00-first-contact proven live on Claude | app | no | 1 | – | M | 4–8 | medium | 4–7 | done | iris-aex.2 | 2026-12-14 16:02 | 2026-12-14 16:55 | 0.8 |
| 3 | verbose-provider | The --verbose line names the provider | app | no | 2 | – | S | 0.3–1 | high | 0.3–1 | done | iris-aex.3 | 2026-12-14 17:14 | 2026-12-15 20:52 | 0.3 |
| 4 | 01-structured-output | Model output becomes validated domain data (notes, reminders, contacts, agent response), retried with the error in context within a limit; a deterministic local mock store | app | no | 1 | – | L | 1–3 | medium | 1–2 | done | iris-aex.4 | 2026-12-15 20:56 | 2026-12-16 18:17 | 1.1 |
| 5 | 02-tools-approval | IRIS acts through declared tools: a registry with risk levels, human approval of critical actions, one single tool turn on both providers | app | no | 2, 4 | – | L | 1.5–3.5 | medium | 1.5–3 | done | iris-aex.5 | 2026-12-17 16:30 | 2026-12-17 18:31 | 1.8 |
| 6 | 03-agent-loop | IRIS pursues a goal on its own: a hand-written loop that proposes, runs and feeds results back, always stops for one of six reasons, traces every turn and asks for approval inside the loop, on both providers | app | no | 5 | – | L | 1.5–3 | medium | 1.5–3 | done | iris-aex.6 | 2026-12-18 00:24 | 2026-12-18 02:20 | 1.1 |
| 7 | 04-context-a | The context of every request is built by one dedicated component, measured and kept within a budget: a stable prefix, oversized tool results moved to an archive the model reads in portions, an explicit error when the minimum does not fit | app | no | 6 | – | L | 1–2.5 | medium | 1.5–2.5 | done | iris-aex.7 | 2026-12-18 10:32 | 2026-12-18 16:38 | 0.9 |
| 8 | 04-context-b | IRIS holds a long conversation without losing what matters: protected messages, compaction into summaries with the original archived, restart from a clean context with a handoff, and an interactive chat command | app | no | 7 | – | L | 1.5–3.5 | medium | 1.5–3 | done | iris-aex.8 | 2026-12-18 16:46 | 2026-12-19 16:05 | 1.7 |
| 9 | web-conversation | One command opens a local page where the person holds a Conversation: requests and answers, steps live and then folded, a column with what was done, messages to keep in mind, narrow layout; critical calls are denied and the page says so | app | no | 8 | prototype docs/prototypes/conversation-screen.md | L | 1.5–3.5 | medium | 1.5–3 | done | iris-aex.9 | 2026-12-19 15:26 | 2026-12-20 21:25 | 3 |
| 10 | web-approval | The page asks in the thread before a critical call, showing its real effect; one yes approves that call only, every doubt is a denial | app | no | 9 | prototype docs/prototypes/conversation-screen.md | L | 1.5–3 | medium | 1.5–3 | done | iris-aex.10 | 2026-12-20 21:27 | 2026-12-23 09:39 | 4.5 |
| 11 | web-shell | The page takes the look of the course's reference screen: side menu with every entry of the finished product, those without a feature yet visible but disabled; Pending, Archive, Outbox and Theme work | app | no | 10 | prototype docs/prototypes/web-shell.md | L | 2–4 | medium | 1.5–3 | done | iris-aex.11 | 2026-12-23 10:43 | 2026-12-23 11:11 | 0.5 |
| 12 | 05-memory-a | IRIS remembers across Conversations: selective memories behind recall, a profile present in every request, notes and reminders kept on this computer, each owner's data apart; menu entry Memory | app | no | 11 | – | L | 1.5–3 | medium | 1.5–2.5 | done | iris-aex.12 | 2026-12-23 11:12 | 2026-12-23 11:47 | 0.6 |
| 13 | 05-memory-b | Conversations are saved and resumed with their Archive: checkpoints per owner, list of saved Conversations in the menu | app | no | 12 | sketch | M | 1–2 | medium |  | done | iris-aex.21 | 2026-12-23 11:47 | 2026-12-23 12:16 | 0.5 |
| 14 | 06-verification-a | What each request costs and leaves behind: a run budget in tokens and money, every run recorded with its trace; menu entry Runs | app | no | 13 | sketch | L | 1–2.5 | medium |  | done | iris-aex.13 | 2026-12-23 12:19 | 2026-12-23 12:43 | 0.5 |
| 15 | 06-verification-b | IRIS checks its own completion and is measured by an evaluation suite: marker, evidence, registered checks, rubric judge; menu entry Evaluations | app | no | 14 | sketch | L | 1.5–3 | medium |  | done | iris-aex.22 | 2026-12-23 12:43 | 2026-12-23 13:11 | 0.5 |
| 16 | 07-framework-rag-a | The loop runs on LangChain's create_agent behind the same contracts, with the same behaviour proven by the suite | app | no | 15 | – | L | 1.5–3 | medium |  | done | iris-aex.14 | 2026-12-23 13:12 | 2026-12-23 14:16 | 0.8 |
| 17 | 07-framework-rag-b | IRIS searches the person's documents by meaning and cites its sources, dates and versions included; menu entry Knowledge | app | no | 16 | sketch | L | 2–3.5 | medium |  | done | iris-aex.23 | 2026-12-23 14:18 | 2026-12-23 15:45 | 1 |
| 18 | 07-framework-rag-c | Memories are found by meaning and web search is real, chosen by configuration | app | no | 17 | sketch | M | 1–2 | medium |  | done | iris-aex.24 | 2026-12-23 16:54 | 2026-12-23 17:26 | 0.5 |
| 19 | knowledge-dates-citations | A document's date written as `data:` counts and a wrong form is an error, and a citation that names only the document is checked | app | no | 18 | – | S | 0.5–1 | high | 0.5–1 | done | iris-aex.27 | 2026-12-23 20:59 | 2026-12-24 11:31 | 1.1 |
| 20 | 08-multimodal-a | IRIS reads images and PDFs, choosing between text and vision with a reason, cites the page they come from and says what the reading cost; the Attach button | app | no | 19 | sketch | L | 1.5–3 | medium | 1.5–3 | done | iris-aex.15 | 2026-12-23 21:09 | 2026-12-26 21:03 | 6.7 |
| 21 | 08-multimodal-b | IRIS writes PDF and DOCX documents in the person's own folder, which its tools cannot leave; menu entry Files | app | no | 20 | sketch | M | 1–2 | medium | 1–2 | done | iris-aex.25 | 2026-12-26 21:19 | 2026-12-27 21:58 | 6.8 |
| 22 | 08-multimodal-c | The chunking of the documents is chosen by measuring it on PDFs with tables, counting only the citations that support the value | app | no | 21 | – | M | 0.8–1.5 | low | 4–7 | done | iris-aex.26 | 2026-12-27 23:03 | 2026-12-28 16:43 | 2.4 |
| 23 | free-table-reading | The textual Reading of a PDF rebuilds its ruled tables, free and with nothing sent; a setting prefers it to the visual one, and the automatic choice stays the course's | app | no | 22 | – | M | 1.5–3 | medium | 2.5–5 | planned | iris-aex.28 |  |  |  |
| 24 | 09-deep-agent-skills | IRIS runs on deepagents with personal and professional profiles, skills, file tools, a plan and external services over MCP; menu entry Settings | app | no | 23 | prototype | XL | 4.5–9 | low | 10–20 | planned | iris-aex.16 |  |  |  |
| 25 | 10-async-jobs | IRIS works in the background: jobs that survive a restart, wait for an Approval and go on until verified, also on a schedule; menu entries Activities and Schedules | app | no | 24 | prototype | XL | 4.5–9 | low | 10–20 | planned | iris-aex.17 |  |  |  |
| 26 | 11-security | IRIS withstands misuse: hostile content never becomes a command, permissions and data exits are checked by code, commands run in a sandbox, a delivery gate asks for evidence; menu entry Security | app | no | 25 | prototype | XL | 5–10 | low | 12–22 | planned | iris-aex.18 |  |  |  |
| 27 | 12-deployment | IRIS is online: a service with login and separate users, releases with a way back, monitoring, emergency stop, Telegram and signed webhooks; menu entries Webhook, Operator and Log out | app | no | 26 | prototype | XL | 7–14 | low | 16–32 | planned | iris-aex.19 |  |  |  |
| 28 | 13-subagents | IRIS delegates bounded tasks to sub-agents when it pays off, never widening permissions, within quotas | app | no | 27 | – | L | 3–6 | low | 5–11 | planned | iris-aex.20 |  |  |  |

## Actuals by phase

Effective hours per phase, written by `mra-effort record` at archive.

| Change id | grill | prototype | research | propose | track | build | verify | fix | update | archive | hotfix | other | Total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 00-first-contact | 0.2 |  |  | 0.1 | 0.1 | 0.5 | 0.3 | 0.1 | 0 |  |  |  | 1.2 |
| anthropic-provider | 0.1 |  |  | 0.1 | 0 | 0.3 | 0.1 | 0 | 0 | 0.1 |  | 0.1 | 0.8 |
| verbose-provider | 0 |  |  | 0 | 0 | 0.1 | 0 |  |  |  | 0 |  | 0.3 |
| 01-structured-output | 0.2 |  |  | 0.1 | 0 | 0.4 | 0.4 | 0 |  | 0 |  |  | 1.1 |
| 02-tools-approval | 0.1 |  |  | 0.1 |  | 0.8 | 0.3 | 0.2 |  | 0.2 |  | 0.1 | 1.8 |
| 03-agent-loop | 0.1 |  |  | 0.1 | 0 | 0.5 | 0.1 | 0.1 | 0 |  |  | 0.2 | 1.1 |
| 04-context-a | 0.1 |  |  | 0.1 | 0.1 | 0.5 | 0.1 | 0 |  | 0 |  |  | 0.9 |
| 04-context-b | 0.1 |  |  | 0.2 | 0.1 | 1.1 | 0.1 | 0.1 |  | 0.1 |  |  | 1.7 |
| web-conversation | 0.1 | 0.4 |  | 0.1 | 0 | 1.5 | 0.5 | 0.2 |  | 0.1 |  |  | 3 |
| web-approval | 0.4 |  |  | 0.1 | 0.1 | 1.2 | 1.7 | 0.7 | 0.2 | 0.1 |  |  | 4.5 |
| web-shell |  |  |  | 0.2 |  | 0.1 | 0.1 | 0.1 |  |  |  |  | 0.5 |
| 05-memory-a |  |  |  | 0.1 |  | 0.3 | 0.1 | 0.1 |  |  |  |  | 0.6 |
| 05-memory-b |  |  |  | 0.1 |  | 0.2 | 0.1 | 0.1 |  |  |  |  | 0.5 |
| 06-verification-a |  |  |  | 0.1 |  | 0.2 | 0.1 | 0.1 |  |  |  |  | 0.5 |
| 06-verification-b |  |  |  | 0.1 |  | 0.2 | 0.1 | 0.1 |  |  |  |  | 0.5 |
| 07-framework-rag-a |  |  |  | 0.1 |  | 0.2 | 0.2 | 0.3 |  |  |  |  | 0.8 |
| 07-framework-rag-b |  |  |  | 0.1 |  | 0.3 | 0.3 | 0.3 |  |  |  |  | 1 |
| 07-framework-rag-c |  |  |  | 0.1 |  | 0.2 | 0.1 | 0.1 |  |  |  |  | 0.5 |
| knowledge-dates-citations | 0.2 |  |  | 0.1 | 0 | 0.6 | 0.2 | 0 |  | 0 |  |  | 1.1 |
| 08-multimodal-a | 0.1 |  |  | 0.1 | 0.1 | 0.9 | 2.6 | 2.8 |  |  |  | 0.1 | 6.7 |
| 08-multimodal-b | 0.2 |  |  | 0.1 | 0.1 | 3.6 | 1.8 | 0.7 | 0.3 | 0.1 |  |  | 6.8 |
| 08-multimodal-c | 0.1 |  |  | 0.2 | 0.1 | 1.5 | 0.4 | 0.2 |  | 0 |  |  | 2.4 |

## Total

- Estimate: 62.6–126.5 h
- Forecast: 93.8–148.3 h
- Progress: 22/28 slices; actual 38.3 h vs. estimated 37.1–75.5 h
- Period: 2026-12-13 18:23 → in progress (UTC)

## Assumptions

- One developer working with the agent; hours are effective hours from `/mra-grill` to `/mra-archive`.
- The constraints above hold for every slice; no framework or extra dependency beyond what each spec allows.
- `00-first-contact` is greenfield: its estimate includes package setup, the test harness, the commands in `iris-app/CLAUDE.md` and writing `docs/product/iris.md`.
- No reference class yet: the first done slice calibrates the scale for the next ones.
- `anthropic-provider` reuses the Provider pattern, harness and configuration of `00-first-contact` (about a third of its work), hence M.
- An Anthropic API key (separate from a Claude subscription) is available for its live runs.
- Actuals come from the orchestrator's session logs only; work run in other sessions (e.g. started inside a worktree or another project folder) is not counted, so actuals may be low. `00-first-contact` measured 1.2 h against 8–14 h: treat it with care as a reference class. Unattributed stretches left out of its actual: project and mra-flow setup, the first `/mra-roadmap`, a status question, the `anthropic-provider` roadmap session.

- Slices 3 and 4 are sized from the actuals of slices 1 and 2 (about a tenth of their scale ranges), not from the size scale: Size names the cut, *Estimate (h)* follows the reference class. The upper bounds leave room for hours the session logs may miss.
- The live run of slice 4 needs credentials, like `iris-aex.1.26`; without them the slice archives without it.
- Slice 5 is sized from the actuals too, with slice 4 (1.1 h, the most similar) as reference, raised for the two provider translations, the new capabilities and the three parked issues. It assumes simulated search and sending, `jsonschema` as the only new dependency, and an archive without live runs if credentials are still missing.
- Slice 6 is sized from the actuals of slice 5 (1.8 h, the most similar), slightly lower: no new tools and no provider translations, but a course contract fixed for good and six stop reasons to prove. It assumes no agent framework, simple accumulation of messages, and an archive without live runs if credentials are still missing.
- Slices 7 and 8 split one course spec (13 requirements, 17 ACs, about twice slice 5 or 6), taken as XL from its drivers; their hours follow the actuals of slices 5 and 6 (1.8 h and 1.1 h), slice 8 wider for group integrity, restart and the chat command. They assume no new dependency, an archive in memory only, simulated summaries in the tests, and an archive of the change without live runs if credentials are still missing.
- Slices 9 and 10 are sized from the actuals of slices 8 (1.7 h, which included the chat) and 5 (1.8 h), not from the size scale: slice 9 wider for the new technology, the first screen and the first browser checks, slice 10 smaller since the approval gate exists and only who is asked changes. They assume one process, one person, one open Conversation, the prototype's variant D as accepted, and an archive without live runs if credentials are still missing.
- 2026-12-20 web-conversation done: actual 3 h vs. estimate 1.5–3.5 h (-14%), the first slice near its upper bound (a page, a server and threads, checked in a real browser). Assigned by hand: three sessions with no command on 2026-12-19 15:26–16:20 UTC (0.4 h, the end of the prototype `conversation-screen`) to prototype, a status question of 2026-12-19 21:40 to verify; left out: the `/mra-roadmap` session that added the slice. Parked outside the slice, small: `iris-5fw`, `iris-5x6`.
- 2026-12-20 web-approval re-estimated after its grill: L, 1.5–3 h (was M, 0.8–2 h), from the actuals of slices 9 (3 h, which included the new technology), 5 (1.8 h) and 8 (1.7 h); it assumes the gate, the server, the page and the browser scripts of slice 9 are extended, not rebuilt.
- 2026-12-23 web-approval done: actual 4.5 h vs. estimate 1.5–3 h, the first slice over its upper bound: 2.4 h went to ten verify runs and their fixes, against 1.2 h of build. Late findings came from the real browser (double clicks and taps on an answer not yet read, a rotated phone), so a slice whose page takes irreversible answers needs those cases in its grill. The measure needs the logs of three folders, for the renames of 2026-12-22: `-home-pc-source-repos-iris`, `-home-pc-source-repos-iris-orch` and `-home-pc-source-repos-iris-iris-orch`. Left out: stretches with no command (devcontainer, renames, questions, the resumed handoff of 2026-12-23) and the two `/mra-roadmap` sessions. Parked outside the slice, small: `iris-3d6`, `iris-ba2`, `iris-2ri`, more notes in `iris-5fw`.
- Slices 11 to 20 are sized from the actuals, not from the size scale: `spec-04` (17 ACs, no screen) took 2.6 h in all, `web-conversation` 3 h, `web-approval` about 2.6 h so far with 4 bugs open. Size names the cut; XL marks the slices likely to be split at their grill.
- Slices 11 to 21 assume: an OpenAI key with prepaid credit before slice 12 (the user tops up 5 dollars; whether it lasts to slice 21 is not known); Docker for the sandbox of `11-security`; a host and a Telegram bot for `12-deployment`; Claude not carried past slice 13.
- 2026-12-27: slices 22 and 24 to 28 (22 to 27 then) are re-estimated in *Revised (h)*, their original ranges kept. Reference class: the slices with a page or a new library measured from the session logs, `web-approval` (4.5 h), `08-multimodal-a` (6.7 h) and `08-multimodal-b` (6.8 h). Slices 11 to 18 (0.5–1 h) are a weak reference: their hours were read from the times of the commits. An XL slice is counted as its split candidates, one change each. `/mra-propose` replaces these ranges from `tasks.md`.
- 2026-12-28: `free-table-reading` (1.5–3 h) is sized from the actuals of `knowledge-dates-citations` (S, 1.1 h) and `08-multimodal-c` (M, 2.4 h), with room for the surprises of PDFs that took `08-multimodal-a` to 6.7 h; it assumes that ruled tables need no guessing, since their lines are drawn, and no new library.
- 2026-12-28, after its grill: `free-table-reading` is 2.5–5 h in *Revised (h)*. That ruled tables need no guessing held only in part: a table that goes on over a page, or whose rows have no lines, needs rules of its own. The range assumes that the rules tried in the grill on the course's PDFs and on ours hold, and that verify does not go on as in `08-multimodal-a` (6.7 h).

## Risks and open points

- [slice 1] Write `docs/product/iris.md` first (our English product spec, section 9 questions left open).
- [slice 1] Our `SOUL.md` (personal mode): language, tone, the "no memory yet" lines.
- [slice 1] Configuration loading with only `openai` and `pytest` allowed (`.env` parsed by hand?).
- [slice 1] CLI flags from the exercises: `--verbose`, `--model`, `--identity`, `IRIS_IDENTITY`.
- [slice 1] How the live run outcome (AC1, AC5) is recorded.
- [slice 1] Package setup and test command recorded in `iris-app/CLAUDE.md`.
- [all] Course model names (`gpt-6-luna`, `gpt-6.1-sol`, `gpt-6-astra`) change often; live runs may need another model.
- [slice 1] Live runs of AC1/AC5 deferred to slice 2 (no OpenAI key; `iris-aex.1.26` deferred): slice 1 is archived without them.
- [slice 2] Default Claude model, and how `IRIS_MODEL` defaults per provider.
- [slice 2] Key variable (`ANTHROPIC_API_KEY`) and a per-provider key in `Settings`.
- [slice 2] `max_tokens`, required by the Messages API: value, configurable or not.
- [slice 2] `stop_reason` → `FINISH_REASONS` mapping (`end_turn`, `max_tokens`, `tool_use`, `refusal`, ...).
- [slice 2] System messages → `system` parameter; no retries, as for OpenAI.
- [slice 2] A provider column in `docs/live-runs.md`; AC1/AC5 of slice 1 run live on Claude and recorded.
- [slice 3] Position of the provider field in the `--verbose` line (proposed: `provider=` first); MODIFIED requirement 'Command-line options' on the cli spec; attach `iris-4ub` to the epic at `/mra-track`.
- [slice 4] `pydantic` dependency and the update of `iris-app/CLAUDE.md` and `pyproject.toml` (ADR-0004).
- [slice 4] Capability names (e.g. `structured-output`, `mock-backend`).
- [slice 4] Entry points beyond the contracts: `structured_hello`, `demo_recupero`, `python -m iris.mock_backend`.
- [slice 4] Retry outside the gateway ("do not change the gateway beyond what recovery needs"), working on both providers.
- [slice 4] `parse` tolerance (a Markdown code fence around JSON), one log line per attempt, a token estimate when attempts run out.
- [slice 4] Exercise 2 (a data type of our own) in scope or not.
- [slice 4] Live run of the retry: separate and recorded.
- [slice 4] module design: `iris/harness/output_parser` (the generate, validate, correct loop the tools step reuses).
- [slice 4] module design: `iris/mock_backend/store` (the store the tools step acts on).
- [slice 5] `iris-h7e`: refuse duplicate JSON keys, nested objects included, in tool arguments and in `parse` (MODIFIED on structured-output).
- [slice 5] `iris-6q6`: a length limit on errors sent to the model or printed, against the requirement to report every problem; same rule for `ToolResult.error` and `parse`.
- [slice 5] `iris-mjt`: which invisible characters to refuse in text, and how the gate shows arguments so that the person approves what they read.
- [slice 5] How `send_message` names its recipient (namesakes, unknown contact, several channels), and what the person approving sees.
- [slice 5] Simulated outbox and search: where they live, how their effects are inspected.
- [slice 5] Answers the gate accepts; interrupted or non-interactive input (default is no).
- [slice 5] Several calls in one turn, some approved and some denied.
- [slice 5] A truncated tool call: both providers report `tool_calls` today, not `length` (review note on `iris-aex.2`).
- [slice 5] Command names and options (`tools_hello`, `demo_strumenti`), current date in the prompt.
- [slice 5] `SOUL.md` says IRIS has no tools and takes no actions: update it.
- [slice 5] The line between side effect and critical for a tool we add (`docs/product/iris.md`, section 9).
- [slice 5] Exercise 2 (a tool of our own) in scope or not.
- [slice 5] Live runs: separate and recorded; credentials still missing (`iris-aex.1.26`).
- [slice 5] module design: `iris/tools/registry`, `iris/gates/approval` and the tool turn (the multi-step loop reuses them).
- [slice 5] Attach `iris-h7e`, `iris-6q6` and `iris-mjt` to the epic at `/mra-track`.
- [slice 6] *Turn*: our glossary term (one request, its calls, one more request) against the course contract's `Turn` (one iteration of the loop); settle the name.
- [slice 6] `run_turn`: reuse, replace or keep next to the loop; where the rule "only `run_turn` runs tools" goes.
- [slice 6] `AgentRun` fields beyond the course's, decided now: the contract cannot grow later.
- [slice 6] A denial in the middle of a turn: what happens to the calls after the denied one.
- [slice 6] Final answers written by the code (limits, error): text and language; what counts as an unrecoverable error.
- [slice 6] Limits: `IRIS_MAX_TURNS` (default 8), `IRIS_MAX_SECONDS`, `IRIS_MAX_TOKENS`; when they are checked, where they are configured.
- [slice 6] Format of `run_id`; the injectable clock.
- [slice 6] Commands: `agent_hello` (`--trace`, `--nega`, `--max-turns`), `demo_ciclo` with its six scenarios; whether `tools_hello` stays.
- [slice 6] `SOUL.md`: say so when the loop stops before finishing.
- [slice 6] `iris-r87`: an answer without calls that is truncated or filtered (attach to the epic at `/mra-track`); `iris-87i` stays parked until a tool reads files or pages.
- [slice 6] Exercise 2 (a degenerating loop, documented with its defence) in scope or not.
- [slice 6] Live runs: separate and recorded; credentials still missing (`iris-aex.1.26`).
- [slice 6] module design: `iris/harness/loop` and `iris/harness/turn_controller` (the later framework steps keep their contract).
- [slice 6] After verify, run the course's contract tests (`materiali/L10-materiali/03_agent_loop/tests/contratti/`) on our code.
- [slice 7] Source spec `materiali/L11-materiali/spec-04_context.md`: R1, R2, R5, R6, R7, R9, R10, R11; AC5, AC6, AC8, AC9, AC12, AC13, AC14.
- [slice 7] `ContextManager.build(run, extra)` takes an `AgentRun`, which holds neither the request nor the system text, and its schema must not change: where the manager gets them.
- [slice 7] The request after a denial and the one after the last turn go through the manager too; which of them may end in `ERROR`.
- [slice 7] The estimate rule of the token counter, and how tool schemas enter it (both providers).
- [slice 7] Policy defaults and names (`IRIS_CONTEXT_MAX_TOKENS`, `IRIS_MAX_TOOL_RESULT_TOKENS`), distinct from the Run's cost limit `IRIS_MAX_TOKENS`.
- [slice 7] Where the current date goes: after the stable prefix, never in it (R2).
- [slice 7] R5: the criterion and the numeric limit of `extra`, with `recall` still returning nothing.
- [slice 7] The archive: line length limit, preview size, what happens when saving fails; how a truncated read says where to go on.
- [slice 7] `iris-87i` (text a tool returns that the provider cannot send): clean or refuse; attach it to the epic at `/mra-track`.
- [slice 7] How the measures are shown (trace, `--verbose`), without new fields in `Turn` or `Usage`.
- [slice 7] `SOUL.md` and the instructions to the model about archive references.
- [slice 7] Terms to settle: context, archive, preview, protected.
- [slice 7] module design: `iris/harness/context_manager` and `iris/harness/context_archive` (the memory step builds on them; signatures fixed by the course).
- [slice 8] Source spec `materiali/L11-materiali/spec-04_context.md`: R3, R4, R8, R12, R13; AC1–AC4, AC7, AC10, AC11, AC15–AC17.
- [slice 8] How a conversation of several Runs meets `build(run, ...)`, made for one Run.
- [slice 8] What is protected by default; the irreversible decisions compaction must never alter (approved and denied critical calls).
- [slice 8] The summary request: prompt, model, what happens when it fails; its cost reported apart, and whether it counts towards the Run's limits.
- [slice 8] Defaults of `IRIS_COMPACT_THRESHOLD` and `IRIS_KEEP_RECENT`; how compaction is switched off for the comparison.
- [slice 8] `iris.chat`: options, `!` to protect a message, the measures and exit commands (names in English?), approval inside a chat, control characters in the answers (`iris-rt4`).
- [slice 8] The demo: which of the course's four scenarios (comparison, archive, restart, budget), and which of them already ship with slice 7.
- [slice 8] Exercise 2: the file listing what we protect and why; the table of measures of two configurations.
- [slice 8] Live runs: separate and recorded, with the cached tokens when the provider reports them; credentials still missing (`iris-aex.1.26`).
- [slice 8] After verify, run the course's contract tests (`materiali/L11-materiali/04_context/tests/contratti/`) on our code; the reference solution stays closed until then, slice 7 included.
- [slice 9] How the steps reach the page while a Run goes on, and how the synchronous loop runs beside the server.
- [slice 9] A button to interrupt a Run, or not (the prototype has none; the chat has Ctrl-C).
- [slice 9] A reloaded page and a second open tab: what each one shows and may do.
- [slice 9] Italian text for the stops and errors that the program writes in English (the `agent-loop` spec stays as it is).
- [slice 9] Command name and options; model, identity and limits from the same settings as `iris.chat`.
- [slice 9] Requests from other sites or other devices are refused by code, with tests (also what starts a Run, not only an Approval).
- [slice 9] Compactions and Restarts: what the page says of them, the Context measures included.
- [slice 9] Declare `ui_paths` for `app` in `mra-flow.toml`, so that `/mra-qa-ui` runs.
- [slice 9] The page's font: served locally or the system's (the prototype loads it from the network).
- [slice 9] module design: the web layer's seam with the loop (slice 10 and later web steps build on it).
- [slice 10] How long the gate waits for an answer, and whether the time limit of the Run goes on meanwhile. Settled by the grill of 2026-12-20: no limit of its own, and the wait does not count.
- [slice 10] A page reloaded or closed while a call waits: shown again, or denied at once. Settled by the grill of 2026-12-20: shown again (ADR-0008 amended).
- [slice 10] Long messages: the recipient stays in view beside the buttons (see `iris-8we` for the terminal).
- [slices 9, 10] No model has ever answered IRIS live (`iris-aex.1.26`): running the live tests before slice 9 is advised, not required.
- [slice 11] Reference: `docs/prototypes/web-shell/reference-home-desktop.png` (home screen only; the inner pages have not been seen).
- [slice 11] What `Laboratorio` holds: no course spec names it; it stays disabled until settled.
- [slice 11] How a disabled entry looks and what it says to a keyboard or screen reader user; phone layout of the menu.
- [slice 11] The right column of the prototype's variant D goes away: messages to Outbox, reminders and notes to Archive; folded steps and the Approval in the thread stay.
- [slice 11] What New conversation does before conversations are saved (slice 13).
- [slice 11] module design: the page's shell (menu entries, routes, enabling an entry), which slices 12 to 28 extend.
- [slice 12] Source spec `materiali/L12-materiali/spec-05_memory.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 12] Per-user views (`for_user`) arrive here, ahead of real users: how far they go before the online slice.
- [slice 12] Live runs of the earlier slices (`iris-aex.1.26`): run them once the OpenAI key exists, before this slice.
- [slice 12] module design: the memory store and its per-user view (later slices build on them).
- [slice 13] Source spec `materiali/L12-materiali/spec-05_memory.md` (R2 checkpoint, `StateManager`, AC8 and the checkpoint part of AC7).
- [slice 13] What a saved Conversation is called and when it is saved: by itself after each request, or when asked.
- [slice 15] Source spec `materiali/L13-materiali/spec-06_verification.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 15] Split candidate: suite and telemetry (R1–R8) | completion check, judge and `RunBudget` (R9–R15).
- [slice 15] What the Runs and Evaluations pages show, and whether the suite can be started from the page.
- [slice 15] module design: the evaluation suite (it must stay green across the framework migrations of slices 16 and 24).
- [slices 16–18] Source spec `materiali/L14-materiali/spec-07_framework_rag.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 16] The suite of slice 14 is green before the migration starts.
- [slice 16] From here on the agent runs on OpenAI only (ADR-0003, amended): what IRIS says when `IRIS_PROVIDER` is `anthropic`.
- [slice 17] Embeddings: `text-embedding-3-small`, relevance threshold 0.3; the texts indexed are sent to OpenAI.
- [slice 16] New dependencies (LangChain here, Chroma in slice 17): ADR in the grill.
- [slice 17] module design: the document index and its citations (08-multimodal extends them).
- [slice 19] No open points: settled by the grill of 2026-12-23 (decisions in the slice epic). A file indexed today without a date may be refused with an error.
- [slices 20–22] Source spec `materiali/L15-materiali/spec-08_multimodal.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 20] Upload in the page: size and type limits, where files live.
- [slices 20, 21] New dependencies for PDF and DOCX: ADR in the grill.
- [slice 20] PDFs join the documents and the citations of slice 17: the position gains the page.
- [slice 21] module design: the workspace and its one way to resolve a path (09-deep-agent-skills adds the file tools).
- [slice 22] Reading six PDFs by vision and asking the questions costs money: the report needs a live run; without it, what can be measured with readings already made.
- [slice 23] Our own slice, no course spec. Bound by AC3 of `materiali/L15-materiali/spec-08_multimodal.md` and its contract test: the automatic choice stays visual on `tabella.pdf`; only a setting changes it.
- [slice 23] The other open points are settled in `docs/grill/free-table-reading.md`.
- [slice 24] Source spec `materiali/L16-materiali/spec-09_deep_agent_skills.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 24] Split candidate: migration with its measure (R1, R2, R15) | profiles and skills (R3, R4, R6, R7) | file tools, dynamic confirmation, plan (R10–R13) | MCP and weather (R5, R8, R9, R14).
- [slice 24] The suite is green before the migration starts.
- [slice 24] Which skills make our professional mode (`docs/product/iris.md`, section 9).
- [slice 24] What Settings holds: the entry's meaning is inferred from its name.
- [slice 24] New dependencies (deepagents, MCP): ADR in the grill.
- [slice 25] Source spec `materiali/L17-materiali/spec-10_async_jobs.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 25] Split candidate: persistent jobs and resume (R1–R3, R6, R7) | persistent approvals (R4, R8) | continuation until verified (R9, R10, R12) | scheduling and user actions (R5, R11).
- [slice 25] Persistent approvals against ADR-0006 and ADR-0008; Pending shows them all.
- [slice 25] module design: the job store and its worker (12-deployment starts jobs from webhooks).
- [slice 26] Source spec `materiali/L18-materiali/spec-11_security.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 26] Split candidate: hostile cases, origin, permissions, output check (R1–R4, R6, R7) | network, irreversible actions, data exits, friction (R11, R12, R15–R17) | sandbox and command review (R5, R8–R10) | evidence and delivery gate (R13, R14).
- [slice 26] Docker for the sandbox: on the host and from the devcontainer, which has no Docker socket today.
- [slice 27] Source spec `materiali/L19-materiali/spec-12_deployment.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 27] Split candidate: service, login, per-user perimeter (R1–R3, R8, R9) | user's memory and pseudonyms (R14, R16) | releases, approved models, stop, log (R4, R5, R17–R19) | monitoring and votes (R6, R7, R20) | approvals from the channel and Telegram (R10) | webhooks (R13) | judge calibration and improvement (R11, R12, R15).
- [slice 27] It extends our page, never a second one; ADR-0008 and constraint 11 (local only) are revised here.
- [slice 27] Where it is hosted, and its cost; the Telegram bot token, created and stored by the user.
- [slice 27] Acceptance walkthrough to follow: `materiali/L19-materiali/demo-iris-online.md` (scheduled activities included).
- [slice 28] Source spec `materiali/L20-materiali/spec-13_subagents.md`; the code-touching parts of that lesson's exercises in scope or not.
- [slice 28] Split candidate: delegation, permissions, telemetry (R1–R7) | validated plan, read-only, quotas (R9–R11) | repeated improvement (R8).
- [slice 28] Whether the page shows a delegation in the steps of an answer.
- [slices 24–27] XL by choice: long verifications and more fix rounds are likely; decide on a split at each grill.
- [slices 16, 24] Two framework migrations under a fixed contract (CS9): the loop's own fields beyond the course (ADR-0007) must survive them.
- [all] A later lesson may ship a revised reference spec: the newest wins, reviewed with `/mra-roadmap`.
- [all] Fixes that bring new bugs: verify and fix took 5.4 h of the 6.7 h of `08-multimodal-a` (48 bugs) and 2.5 h of the 6.8 h of `08-multimodal-b` (23 bugs, the last three failed verify runs for one P4 bug each). After two fixes of the same rule, decide the rule as a whole again before a third.
- [slice 22] Its result depends on how the tables of the PDFs are read, the part that cost most in `08-multimodal-a`.
- [slices 24–27] With the ranges of 2026-12-27 a split is advised at each grill; the decision stays there.

## Log

- 2026-12-13 created: initiative `iris` from lesson L7 (`specifica-iris.md`, `spec-00_first_contact.md`); one slice, later slices added per lesson.
- 2026-12-14 revised (trigger: roadmap impact from verify of `00-first-contact`): added slice 2 `anthropic-provider` (M, 4–8 h, medium), our own slice, depends on slice 1; ADR-0003; live runs of AC1/AC5 moved from slice 1 to slice 2.
- 2026-12-14 00-first-contact: processed roadmap impact (verify 2026-12-14): new slice `anthropic-provider` added as row 2; slice 1 archives without live runs (`iris-aex.1.26` deferred to slice 2).
- 2026-12-14 00-first-contact done: actual 1.2 h vs. estimate 8–14 h (-91%); live runs AC1/AC5 deferred to `anthropic-provider`.
- 2026-12-14 anthropic-provider done: actual 0.8 h vs. estimate 4–8 h (-90%); live runs AC1/AC5 on Claude and OpenAI still deferred (`iris-aex.1.26`, now under the initiative epic: needs credentials).
- 2026-12-14 revised (trigger: lesson L8 arrived, and a roadmap impact from the hotfix of `iris-4ub`): added slice 3 `verbose-provider` (S, 0.3–1 h, high), our own slice, depends on slice 2; added slice 4 `01-structured-output` (L, 1–3 h, medium) from `materiali/L8-materiali/spec-01_structured_output.md`, depends on slice 1, kept as one slice; ADR-0004 (Pydantic v2); estimates of slices 3–4 from the actuals of slices 1–2.
- 2026-12-14 anthropic-provider: processed roadmap impact (hotfix 2026-12-14): new slice `verbose-provider` added as row 3 (the `--verbose` format is fixed by the cli spec, so `iris-4ub` was escalated out of the hotfix path; note recorded on the initiative epic `iris-aex`, since the epic of `anthropic-provider` is closed).
- 2026-12-15 verbose-provider done: actual 0.3 h vs. estimate 0.3–1 h (-70%); includes the hotfix attempt on `iris-4ub` that became this slice; roadmap sessions, the `iris-zst` hotfix and unrelated stretches left out.
- 2026-12-16 01-structured-output done: actual 1.1 h vs. estimate 1–3 h (-63%); live runs not executed, added to the deferred `iris-aex.1.26`.
- 2026-12-17 revised (trigger: lesson L9 arrived): added slice 5 `02-tools-approval` (L, 1.5–3.5 h, medium) from `materiali/L9-materiali/spec-02_tools_approval.md`, depends on slices 2 and 4, kept as one slice; ADR-0005 (`jsonschema`); `iris-h7e`, `iris-6q6` and `iris-mjt` are solved in it, for the existing parser too; estimate from the actuals of the done slices.
- 2026-12-17 02-tools-approval done: actual 1.8 h vs. estimate 1.5–3.5 h (-49%); live runs not executed, left in the deferred `iris-aex.1.26`; parked outside the slice, small: `iris-8we`, `iris-auo`, `iris-rt4`, `iris-r87`, `iris-d7s`, `iris-87i`.
- 2026-12-18 revised (trigger: lesson L10 arrived): added slice 6 `03-agent-loop` (L, 1.5–3 h, medium) from `materiali/L10-materiali/spec-03_agent_loop.md`, depends on slice 5, kept as one slice (the `AgentRun` contract is fixed whole); `iris-r87` is an open point of it, `iris-87i` stays parked; estimate from the actuals of slice 5.
- 2026-12-18 03-agent-loop done: actual 1.1 h vs. estimate 1.5–3 h (-63%); live runs not executed, left in the deferred `iris-aex.1.26`; `iris-r87` closed by the slice; parked outside the slice, small: `iris-zow`.
- 2026-12-18 revised (trigger: lesson L11 arrived): `materiali/L11-materiali/spec-04_context.md` taken as XL and split into slice 7 `04-context-a` (L, 1–2.5 h, medium; manager, budget, measures, archive; depends on slice 6) and slice 8 `04-context-b` (L, 1.5–3.5 h, medium; protection, compaction, restart, our `iris.chat`; depends on slice 7), archive first so that compaction never loses anything; own token estimate, no tokenizer library; `iris-87i` moves from parked into slice 7; estimates from the actuals of slices 5–6.
- 2026-12-18 04-context-a done: actual 0.9 h vs. estimate 1–2.5 h (-64%); live run not executed, left in the deferred `iris-aex.1.26`; `iris-87i` closed by the slice; parked outside the slice, small: `iris-4hf`, `iris-y6h`, `iris-6y7`.
- 2026-12-19 04-context-b done: actual 1.7 h vs. estimate 1.5–3.5 h (-51%); live run not executed, left in the deferred `iris-aex.1.26`; parked outside the slice, small: `iris-d54`, `iris-qls`, `iris-tb4`.
- 2026-12-19 revised (trigger: explicit request, after the prototype `docs/prototypes/conversation-screen.md`): added slice 9 `web-conversation` (L, 1.5–3.5 h, medium), depends on slice 8, and slice 10 `web-approval` (M, 0.8–2 h, medium), depends on slice 9, our own slices; a local web app ahead of the course's "online" capability, split so that the first slice can send nothing; ADR-0008 (amends ADR-0006) and ADR-0009; estimates from the actuals of slices 5 and 8.
- 2026-12-20 web-conversation done: actual 3 h vs. estimate 1.5–3.5 h (-14%); verify passed at the fourth run (six bugs of the final review, then 3, 1 and 1 found by verify, all fixed); parked outside the slice, small: `iris-5fw`, `iris-5x6`.
- 2026-12-20 revised (trigger: roadmap impact from the grill of `web-approval`): slice 10 from M, 0.8–2 h to L, 1.5–3 h, confidence medium.
- 2026-12-20 web-approval: processed roadmap impact (grill 2026-12-20): larger: range 0.8–2 h → 1.5–3 h (the wait with wake-up on restart and close, a clock without the waits, steps shown as they happen, first answer wins, four box states, tab title and announcement, the demo's new request); cut and dependencies unchanged.
- 2026-12-23 revised (trigger: explicit request, lessons L12 to L20 read whole): added slices 11 `web-shell` (our own, from the course's reference screen) and 12 to 20, one per course spec `spec-05` to `spec-13`, in course order, each depending on the previous one; XL slices kept whole by user decision, the split decided at each grill; OpenAI everywhere, embeddings included, Claude not extended past slice 13 (ADR-0003 amended); 39–78 h added, from the actuals of slices 7 to 10.
- 2026-12-23 web-approval done: actual 4.5 h vs. estimate 1.5–3 h (+50%); verify passed at the tenth run; integrated through the pull request https://github.com/Ancora-Ancora/iris-app/pull/1 (merge `c2ca275`).
- 2026-12-23 web-shell proposed: 1.5–3 h (was 2–4 h), from its three tasks and the actuals of slices 9 (3 h, server and page from nothing) and 10; no server or loop change. The grill's choices were delegated by the user; the course adds nothing to this slice.
- 2026-12-23 web-shell done: actual 0.5 h vs. estimate 1.5–3 h, read from the times of the commits (the phases ran without their commands, so `mra-effort measure` attributes nothing); five bugs found by the reviews and fixed, verify passed at the second run; integrated through the pull request https://github.com/Ancora-Ancora/iris-app/pull/2 (merge `0e43fe8`).
- 2026-12-23 revised (trigger: grill of `05-memory`, choices delegated by the user): `spec-05_memory.md` split into slice 12 `05-memory-a` (L, 1.5–3 h: memories, profile, kept records, page Memory; AC1–AC7, AC9–AC11) and slice 13 `05-memory-b` (M, 1–2 h: `StateManager`, checkpoints, saved Conversations in the menu; AC8 and the checkpoint part of AC7), in place of one slice of 2.5–5 h; the cut follows what the person can use, not the spec's order: the profile belongs with the memories; the later slices move by one number; ADR-0010.
- 2026-12-23 05-memory-a done: actual 0.6 h vs. estimate 1.5–2.5 h, read from the times of the commits as for slice 11; seven bugs found by the two reviews and fixed; integrated through https://github.com/Ancora-Ancora/iris-app/pull/3 (merge `08254bc`). The live run of AC1 and AC9 waits for the user's ok.
- 2026-12-23 05-memory-b proposed: 1–2 h confirmed, four tasks; the page saves by itself, the chat when asked (ADR-0011); choices and the sketch of the menu delegated by the user.
- 2026-12-23 05-memory-b done: actual 0.5 h vs. estimate 1–2 h, read from the times of the commits as for slices 11 and 12; six bugs found by the two reviews and fixed; integrated through https://github.com/Ancora-Ancora/iris-app/pull/4 (merge `5fe58bb`). Lesson L12 is complete but for the live run of AC1 and AC9, which waits for the user's ok.
- 2026-12-23 revised (trigger: grill of `06-verification`, choices delegated by the user): `spec-06_verification.md` split into slice 14 `06-verification-a` (L, 1–2.5 h: `RunBudget`, prices, telemetry, traces, page Runs; R6, R7, R14, R15) and slice 15 `06-verification-b` (L, 1.5–3 h: suite, completion check, judge, page Evaluations; R1–R5, R8–R13), in place of one slice of 3.5–7 h; the judge spends on the budget and the suite reads the traces, hence the order; the later slices move by one number; ADR-0012.
- 2026-12-23 06-verification-a done: actual 0.5 h vs. estimate 1–2.5 h, read from the times of the commits; seven bugs found by the two reviews, six fixed and one settled in the spec (Runs cut short are not recorded); integrated through https://github.com/Ancora-Ancora/iris-app/pull/5 (merge `1dc231a`).
- 2026-12-23 06-verification-b proposed: 1.5–3 h confirmed, four tasks; reports are files apart from the person's runs (ADR-0013), the page does not start the suite; preview from prototype to sketch, since the view reuses the pattern of `Esecuzioni`; choices delegated by the user.
- 2026-12-23 06-verification-b done: actual 0.5 h vs. estimate 1.5–3 h, read from the times of the commits; ten bug issues filed from the two reviews and fixed; integrated through https://github.com/Ancora-Ancora/iris-app/pull/6 (merge `987ab1c`). Lesson L13 is complete but for the live suite, which waits for the user's ok.
- 2026-12-23 revised (trigger: grill of `07-framework-rag`, choices delegated by the user): `spec-07_framework_rag.md` split into slice 16 `07-framework-rag-a` (L, 1.5–3 h: the loop on LangChain; R1–R3), slice 17 `07-framework-rag-b` (L, 2–3.5 h: documents, embeddings, citations, dates, page Knowledge; R4–R8, R11–R13) and slice 18 `07-framework-rag-c` (M, 1–2 h: memory by meaning, real web search; R9, R10), in place of one slice of 4–8 h; the migration goes alone because the suite must prove it changes nothing; the embeddings of the documents come before the memory that shares them; the later slices move by two numbers.
- 2026-12-23 07-framework-rag-a proposed: 1.5–3 h confirmed, three tasks; the framework's chat component is a bridge on `LLMProvider`, so Claude keeps working in the loop (ADR-0014); choices delegated by the user.
- 2026-12-23 07-framework-rag-a done: actual 0.8 h vs. estimate 1.5–3 h, read from the times of the commits without the pause of the usage limit; four bug issues from the two reviews and one found by a course contract, fixed; 4,000 generated scripts without a difference from the old cycle; integrated through https://github.com/Ancora-Ancora/iris-app/pull/7 (merge `c1555b9`). The course contracts of L14 ask for more than `spec-06` says on two points of the completion check: noted on the epic.
- 2026-12-23 07-framework-rag-b proposed: 2–3.5 h confirmed, five tasks; one folder and one command, the program checks every citation, the page is read only (ADR-0015); preview from prototype to sketch, since the view reuses the pattern of `Archivio`; choices delegated by the user.
- 2026-12-23 07-framework-rag-b done: actual 1 h vs. estimate 2–3.5 h, read from the times of the commits without the pause between two sessions; 13 bug issues from two rounds of review, fixed; integrated through https://github.com/Ancora-Ancora/iris-app/pull/8 (merge `5ecf2c1`). Real embeddings are not tried yet: the live run waits for the user's ok.
- 2026-12-23 07-framework-rag-c proposed: 1–2 h confirmed, four tasks; vectors beside the Memories, those already kept stay found by words; the real search is OpenAI's hosted one, off by default and charged to the budget (ADR-0016); preview sketch, since the pages found join `Fonti`; choices delegated by the user.
- 2026-12-23 07-framework-rag-c done: actual 0.5 h vs. estimate 1–2 h, read from the times of the commits; 6 bug issues from two reviews, fixed; integrated through https://github.com/Ancora-Ancora/iris-app/pull/9 (merge `abb5393`). Real embeddings and a real search are not tried yet: they need the person's consent.
- 2026-12-23 revised (trigger: grill of `08-multimodal`, choices delegated by the user): `spec-08_multimodal.md` split into slice 19 `08-multimodal-a` (L, 1.5–3 h: images, the two readings, the automatic choice, PDFs among the documents, the Attach button; R1–R7), slice 20 `08-multimodal-b` (M, 1–2 h: the person's folder and the documents written there, page Files; R8–R10) and slice 21 `08-multimodal-c` (M, 0.8–1.5 h: chunkings compared on tables, citations that support a value; R11, R12), in place of one slice of 3–6 h; preview from prototype to sketch, since the button and the entry were settled by the prototype `web-shell`; the later slices move by two numbers.
- 2026-12-23 revised (trigger: grill of the documents' dates and citations, choices delegated by the user): new slice 19 `knowledge-dates-citations` (S, 0.5–1 h, high: one repo, two requirements of `knowledge`, no contract change, no screen, no open point; reference: the M slices of the same day at 0.5 h), before `08-multimodal-a`, which extends the same citations with the page; the later slices move by one number. The 0.5–1 h follows the actuals, not the size scale.
- 2026-12-23 knowledge-dates-citations proposed: 0.5–1 h confirmed, two tasks that do not depend on each other; settled in the design: a date in another shape is an error only in a block that is a header, two dates that differ are an error under one name too, and a document counts as cited only in brackets right after the words.
- 2026-12-24 knowledge-dates-citations done: actual 1.1 h vs. estimate 0.5–1 h (+10%), measured by `mra-effort` and confirmed by the user, without 0.1 h of commands of no phase and the unattributed stretches, which belong to other work; four bugs found by the reviews of build and verify, fixed; verify passed at the second run; integrated through https://github.com/Ancora-Ancora/iris-app/pull/18 (merge `379eb8e`). Minor leftovers are in `iris-2yr`, not a slice.
- 2026-12-24 08-multimodal-a proposed: 1.5–3 h confirmed, eight tasks (reference: `07-framework-rag-b`, five tasks in 1 h); textual Reading by `pdfplumber`, visual by the model page by page (ADR-0017), Attachments as files of their Owner (ADR-0018); choices delegated by the user.
- 2026-12-26 08-multimodal-a done: actual 6.7 h vs. estimate 1.5–3 h (+123%), measured by `mra-effort` and confirmed by the user; the build took 0.9 h, verify and fix 5.4 h: about ten more rounds, most of them on how text in columns is told from a list in a PDF; integrated through https://github.com/Ancora-Ancora/iris-app/pull/19 (merge `780ef0e`). Minor leftovers are in `iris-2yr`, `iris-j3x`, `iris-5fc`, `iris-v6t` and `iris-u2e`, not a slice.
- 2026-12-26 08-multimodal-b proposed: 1–2 h confirmed, five tasks (reference: `07-framework-rag-b`, five tasks in 1 h; the overrun of `08-multimodal-a` came from guessing the layout of PDFs, which writing one does not need); module design of the Workspace done, for `09-deep-agent-skills` too; settled in the design: a PDF also refuses right-to-left text and characters beyond U+FFFF, which ReportLab spoils in silence (ADR-0019 made precise).
- 2026-12-27 08-multimodal-b done: actual 6.8 h vs. estimate 1–2 h (+240%), measured by `mra-effort` and confirmed by the user, without 0.2 h of commands and questions of no phase; the build took 3.6 h, and eight failed verify runs with their fixes 2.4 h, the last ones on small side effects of the fix before; integrated through https://github.com/Ancora-Ancora/iris-app/pull/20 (merge `18d518d`). Still by hand: a created DOCX opened in Word. Minor leftovers are in `iris-e4b`, `iris-wdg` and `iris-5g1`, not a slice.
- 2026-12-27 revised (trigger: roadmap impact from the archive of `08-multimodal-b`): only the ranges of the open slices change, confirmed by the user; cut, order and dependencies stay. *Revised (h)*: 08-multimodal-c 2–4 (was 0.8–1.5, confidence medium → low), 09-deep-agent-skills 10–20 (was 4.5–9), 10-async-jobs 10–20 (was 4.5–9), 11-security 12–22 (was 5–10), 12-deployment 16–32 (was 7–14), 13-subagents 5–11 (was 3–6); work left 55–109 h (was 24.8–49.5 h).
- 2026-12-27 08-multimodal-b: processed roadmap impact (archive 2026-12-27): larger: the open slices re-estimated from the measured actuals of slices 10, 20 and 21; no slice added, split or dropped.
- 2026-12-27 08-multimodal-c proposed: 4–7 h (was 2–4, original 0.8–1.5), seven tasks; reference: `08-multimodal-a` (6.7 h) and `08-multimodal-b` (6.8 h, five tasks). Reasons: it touches the matcher of the Citations, where a fix easily brings a new bug, adds a chunking, a line in the page, a corpus drawn by us and a comparison with a live run. Size M holds, no split.
- 2026-12-28 08-multimodal-c done: actual 2.4 h vs. estimate 0.8–1.5 h (+60%), under the revised 4–7 h, measured by `mra-effort` and confirmed by the user, without 0.5 h of commands and questions of no phase, all before the grill; three verify runs, eight bugs. The chunking chosen by measure is `table` 1200/100, by one cell found over `table` 800/100. Integrated through https://github.com/Ancora-Ancora/iris-app/pull/21 (merge `64b58c8`). Minor leftovers are in `iris-9p3`, `iris-zm9`, `iris-578` and `iris-wf4`, not a slice.
- 2026-12-28 revised (trigger: roadmap impact from the grill of `08-multimodal-c`): new slice 23 `free-table-reading` (S, 1.5–3 h, medium), of our own, before `09-deep-agent-skills`, which now waits for it by choice of order; the later slices move by one number. User decision: the textual Reading rebuilds ruled tables always, the automatic choice stays the course's (AC3), and a setting prefers the free Reading.
- 2026-12-28 08-multimodal-c: processed roadmap impact (grill 2026-12-27): new slice: `free-table-reading` added as row 23; the automatic choice is not changed for everyone, as the note supposed, because AC3 of the course and its contract test want it visual on a ruled table.
- 2026-12-28 08-multimodal-c: processed roadmap impact (propose 2026-12-27): larger: no change: the slice is done in 2.4 h, under its revised 4–7 h; the ranges of the open slices stay, since one lower actual does not outweigh the slices with a new library or screen.
- 2026-12-28 revised (trigger: roadmap impact from the grill of `free-table-reading`), confirmed by the user: `free-table-reading` S → M, *Revised (h)* 2.5–5 (original 1.5–3), confidence medium; cut, order, dependencies and the other slices stay.
- 2026-12-28 free-table-reading: processed roadmap impact (grill 2026-12-28): larger: range 1.5–3 h → 2.5–5 h, for the headings of tables that go on over a page, the tables that cannot be rebuilt and a drawn fixture for each case; no split. PR #21, which it needed, was merged the same day.
