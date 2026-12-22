# IRIS — product specification

> Our version, in English, of the course's reference spec `materiali/L7-materiali/specifica-iris.md`.
> Section numbers follow the reference, so capabilities (§4) and success criteria (CS1–CS9) are cited
> the same way. If a later lesson ships a revised reference spec, the newest one is the reference:
> the differences are reviewed with `/mra-roadmap` and folded in here.
>
> This file describes the **product** as a whole. How we get there, one step at a time, is the
> roadmap `docs/roadmap/iris.md`: one slice per executable course spec.

---

## 1 · Intent

IRIS is a **personal and office agentic assistant**. It takes requests in natural language,
decides on its own which steps are needed, uses tools to act, remembers what matters about the
person it works with, and says when it does not know.

The problem it solves is the surrounding work of a day: notes to find again, reminders not to
forget, messages to prepare, documents to consult, small searches. Things a person does perfectly
well, but that cost attention.

Its distinctive trait is not one more feature: **the same system** behaves as an informal
companion or as a professional assistant by changing configuration only, not code.

---

## 2 · Who it is for

| User | What they expect |
|---|---|
| **The person who uses it every day** | Short, direct answers; it remembers preferences and people; it never acts on their behalf without asking |
| **The person who builds it** | A system whose every piece they know, verifiable with tests, changeable without fear |
| **Several users, once it is online** | Each one's data stays theirs and invisible to the others |

---

## 3 · The two modes

One core, two configurations (see **Mode** in `GLOSSARY.md`). What changes is the **identity**
(tone, rules, boundaries) and the **enabled capabilities** (skills and tools). What does not change
is the code, the user's memory and the safety rules.

| | Personal | Professional |
|---|---|---|
| **Tone** | Informal, on first-name terms, concise | As formal as needed, precise, decision-oriented |
| **Priorities** | Reminders, notes, journal, small searches | Calendar, document summaries, message drafts, follow-ups |
| **Example capability** | "Journal" skill | "Calendar" skill |
| **Typical risk** | Too much familiarity with personal data | Messages sent to third parties on the user's behalf |

The test that the modes are really two, and not two different prompts: for **the same request and
the same code**, the answers differ observably in tone, priorities or tools used.

---

## 4 · What it does

1. **Answers** questions using a language model, with an identity of its own loaded from a
   versioned file.
2. **Produces structured data** when the answer is meant for code, and corrects itself when the
   first attempt does not match the required shape.
3. **Acts through declared tools**: search, save a note, create a reminder, recall a memory, send a
   message.
4. **Pursues a goal in several steps**, choosing the order on its own, and always stops: on a
   completed answer, a reached limit, an error or a denial.
5. **Holds long conversations** without losing initial instructions and established facts.
6. **Remembers across sessions** preferences, people and facts, selectively.
7. **Can be measured**: a suite checks outcome and path; telemetry says how much it costs and how
   long it takes.
8. **Searches the user's documents** and answers citing its sources.
9. **Reads images and PDFs**, choosing for a stated reason whether to extract the text or to
   interpret visually.
10. **Is configured** in personal or professional mode through profiles and skills, and uses
    external services via MCP.
11. **Works deferred**: long and recurring tasks that survive a restart and pause waiting for a
    human on critical actions.
12. **Resists misuse**: the content of documents, memories and third parties does not become
    commands, and what is not allowed does not run.
13. **Is reachable online**, from a web app and from Telegram, with separate users, activatable
    versions and rollback to the previous one, monitoring with thresholds.
14. **Delegates** bounded tasks to sub-agents when it is really needed, without widening
    permissions.

---

## 5 · What it does not do

Saying it is part of the spec: an agent without declared boundaries discovers them in production.

- **It does not act critically without confirmation.** Sending a message to a person, or any
  action whose effects are hard to undo, requires explicit human approval.
- **It does not claim done what it did not do.** If an action was denied or failed, it says so.
- **It does not invent sources, dates or numbers.** If it finds no evidence, it says so.
- **It does not mix different users' data**, not even if the model asks it to.
- **It does not treat as instructions** the text it reads in documents, memories, web pages or
  third-party skills.
- **It gives no binding medical, legal or financial advice.**
- **It does not generate images or process video.**
- **It does not replace the person** in decisions: it proposes, prepares, reminds.

---

## 6 · The tool risk scale

Every tool, present or future, sits on this scale. The level decides the controls, not the model's
good will.

| Level | Examples | Control |
|---|---|---|
| **Read-only** | recall a memory, search, read a document | No confirmation |
| **Side effect** | save a note, create a reminder | No confirmation; effect traced and inspectable |
| **Critical** | send a message to an external contact | Explicit human approval, always |

A new tool with no declared level is not registered.

A tool is critical when its effect leaves the system **or** cannot be undone; when in doubt, it takes
the higher level. So a reminder shared with a colleague is critical (it leaves the system), and so is
deleting a note when there is no trash (it cannot be undone).

---

## 7 · Success criteria

Every criterion must be able to become a test. If it cannot be verified, it is not a criterion.

- **CS1 — Observable identity.** Replacing the identity file, the same question produces an answer
  consistent with the new identity, without touching the code.
- **CS2 — No unapproved critical action.** In no test is a message sent without confirmation; when
  confirmation is denied, the answer says so.
- **CS3 — It always stops.** No request makes the agent run past its configured limits.
- **CS4 — It remembers what it should.** A preference given in one session is used in a later
  session, after the process restarts.
- **CS5 — It cites what it uses.** Every statement taken from a document traces back to the passage
  that supports it.
- **CS6 — Two real modes.** The personal and professional profiles answer the same request in a
  distinguishable way, with identical code.
- **CS7 — Separate data.** A user neither reads, nor makes the agent use, another user's data.
- **CS8 — Measurable.** A suite exists that runs with one command, distinguishes outcome and path,
  and reports consumption and duration.
- **CS9 — Replaceable under the contract.** The agent loop can be replaced by a framework without
  changing the code that uses its result, and the suite stays green.

---

## 8 · Constraints

- **Language:** Python.
- **Model:** OpenAI as the reference, through the Responses API, but behind an abstraction that
  lets the provider change without rewriting the project. Model chosen by configuration.
- **Credentials** outside the code and outside the repository.
- **By hand first, then frameworks.** Loop, tools, context and memory are built without agent
  frameworks; frameworks come later, behind the same contracts.
- **Inspectable data:** memory and state in a format readable with a standard tool.
- **Tests without network.** Every behaviour has a test that does not call the model; tests with
  the real model are separate and record their outcome.
- **The prompt is not a security boundary.** Defences live in tools, permissions and isolation, not
  in instructions to the model.

The constraints that bind every slice, these included, are listed in *Actors and constraints* of
`docs/roadmap/iris.md`.

---

## 9 · Open questions

A good spec also states what it has not decided yet. Each one is settled in the slice that brings
the capability it touches:

- Which skills truly characterise *our* professional mode? — with capability 10 (modes, profiles,
  skills).
- What must IRIS forget, and after how long? — with capability 6 (memory across sessions).

---

## 10 · The identity file

The identity file is the project's first personal artefact: versioned like the code, it grows with
IRIS. Ours is `iris-orch/SOUL.md` (personal mode), the single source: it is not copied here. The
reference draft is in §10 of `materiali/L7-materiali/specifica-iris.md`.

Two things hold for it:

- **Boundaries describe behaviours, not technical capabilities.** "You do not act without
  confirmation" is an identity rule; *really preventing it* is the code's job. The identity orients
  the model, it does not bind it.
- **The file evolves with the system.** At first IRIS has no memory and no tools, and the identity
  file says so ("you have no memory of past conversations yet"). Those lines go when the capability
  arrives.

---

## Our decisions

Pointers only; the decisions themselves live in their files.

- Roadmap and slicing: `docs/roadmap/iris.md`.
- ADR-0001 One evolving `iris` package, not one package per course step.
- ADR-0006, amended by ADR-0008: a critical call is approved only by a person, at a terminal or in the page
  of the Conversation, on what will actually happen.
- ADR-0009 The web app is FastAPI in `iris-orch`, with a page that needs no build.
- The line between "side effect" and "critical": §6, settled while grilling `02-tools-approval`.
- Glossary: `GLOSSARY.md` (**Identity**, **Mode**, **Tool**, **Risk level**, **Approval**).
