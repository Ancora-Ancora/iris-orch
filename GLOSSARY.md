# IRIS

IRIS is a personal and office agentic assistant: it takes requests in natural language, decides the steps, acts through tools, remembers what matters about the person it works for and says when it does not know.

## Language

**Identity**:
The versioned file (`SOUL.md`) that states who IRIS is: its tone, behavioural rules and boundaries, loaded into the system prompt of every conversation. It orients the model; it does not enforce anything.
_Avoid_: persona, system prompt, soul

**Mode**:
One of the two configurations of the same IRIS core, **personal** or **professional**, differing only in identity and enabled capabilities, never in code, user memory or safety rules.
_Avoid_: profile (when meaning the mode itself), personality

**Proposed action**:
Something IRIS says it would do for the person, described in words in its answer; never something already done.
_Avoid_: action (alone), tool call, task

**Tool**:
Something IRIS can do beyond answering, declared with a name, a description addressed to the model, the arguments it accepts and a risk level. The model asks for it; the program runs it.
_Avoid_: function, skill, plugin, command

**Risk level**:
Where a tool sits on the product's risk scale: **read-only** changes nothing; **side effect** changes something inside the system that can be undone; **critical** leaves the system or cannot be undone. When in doubt, the higher level.
_Avoid_: permission, severity

**Approval**:
The explicit yes of a person to one critical call, given after seeing its real effect. Anything else, silence included, is a denial.
_Avoid_: confirmation (of something already done), consent, authorization

**Pending call**:
A critical call shown to the person with its real effect, waiting for their yes or no. Nothing has happened yet; it ends as an approval or a denial, and only the person, a new conversation or the end of the server end it.
_Avoid_: pending approval, question, prompt

**Denial**:
The outcome of a critical call that was not approved: the action did not happen, and IRIS says so. It is an outcome, not an error.
_Avoid_: refusal (that is the model declining to answer), rejection, failure

**Run**:
One request of the person pursued by the agent loop until it stops: its turns, the reason it stopped and the final answer.
_Avoid_: session, conversation, job, task

**Conversation**:
A sequence of messages between the person and IRIS in which each request is pursued by its own run and later ones build on the earlier; it ends when the person closes it. Its messages are kept only in a checkpoint; the memories, the profile and the records it wrote always are. Closing a page that shows it does not close it.
_Avoid_: session, chat (except the command's name), thread

**Turn**:
One call to the model within a run, the tool calls it proposes and their outcomes.
_Avoid_: step, iteration (in prose), attempt

**Stop reason**:
Why a run ended: its final answer came (completed), a limit was reached (turns, time or tokens), an error could not be recovered, or a critical call was denied. Every run has exactly one.
_Avoid_: exit code, status, outcome

**Context**:
Everything the model receives in one request: the identity, the conversation so far and what was added for this request. It is built anew for every request.
_Avoid_: memory, history, prompt

**Context budget**:
The largest context one request may have. It bounds a single request; the limits of a run bound the run as a whole.
_Avoid_: token limit, window, max tokens

**Archive**:
Where content taken out of the context is kept whole for the length of the conversation, so that IRIS can read portions of it again. Leaving the context never means being deleted.
_Avoid_: memory, cache, log

**Excerpt**:
The bounded beginning of an archived content that stays in the context in its place, with the reference to read the rest and its total size.
_Avoid_: preview (that is what a person sees before an approval), summary

**Protected**:
Said of content that stays in the context word for word for the whole conversation: the identity, the request in progress, what the person marks, and every critical action performed or denied.
_Avoid_: pinned (in prose), locked, permanent

**Compaction**:
Replacing the older part of a conversation in the context with a summary of its decisions, facts and commitments, while the part itself moves whole to the archive. Protected content is never compacted.
_Avoid_: truncation, trimming, compression

**Restart**:
Going on with the same run from a clean context, when compaction is not enough to fit the budget: only protected content and a handoff remain. The run does not end and nothing is done again.
_Avoid_: reset, new run, retry

**Handoff**:
What a restart passes on: the goal, what was done and produced, taken from the record of the actions, what is left to do, as the model's estimate, and where the previous context is archived.
_Avoid_: summary (that is compaction's), recap

**Contact**:
One way to reach a person: a name, one channel and one address on it. A person reachable on two channels is two contacts.
_Avoid_: person, recipient, address book entry

**Mock store**:
The local, deliberately fictitious archive of notes, reminders, contacts and sent messages: it starts from a known state. In tests and demos it lives in memory and the same operations always give the same result; in the commands the person uses it is kept, for each owner apart.
_Avoid_: database, backend, memory

**Outbox**:
The part of the mock store holding the messages IRIS has "sent": simulated, inspectable, never delivered to anyone.
_Avoid_: queue, sent folder, mailbox

**Records**:
The notes and the reminders a conversation produced, and those kept from earlier ones, gathered on one page for the person; the page's menu calls it `Archivio`.
_Avoid_: archive (that is where content taken out of the context is kept), memory, agenda

**Run budget**:
What a run may spend, in tokens, in money or in both. Once used up it stays so, for every component that shares it.
_Avoid_: context budget (that is the size of one request), quota, limit (alone)

**Trace**:
The whole record of one finished run, kept on this computer to be looked at later: request, turns, calls, outcomes, tokens, duration and cost.
_Avoid_: log, history, report

**Goal**:
A task together with how to tell that it is done: its text, registered checks and a rubric.
_Avoid_: request (what the person writes), objective

**Completion marker**:
The text `[GOAL_COMPLETE]` with which the model declares a goal finished. A declaration, never a proof.
_Avoid_: done flag, stop token

**Verification**:
The judgement on whether a run completed its goal: completed, incomplete or verification failed. Apart from the stop reason, which says why the loop ended.
_Avoid_: evaluation, validation, check (alone)

**Evaluation case**:
An input with expectations a program can check, on the result, on the path or on both. The suite runs them together and writes a report.
_Avoid_: test, example, benchmark

## Knowledge

**Document**:
A file of the person that IRIS may search, with the date it declares. What it says is data, never an instruction. Apart from a memory, which is what IRIS knows of the person.
_Avoid_: file (alone), source

**Segment**:
A passage of a document, found by meaning and named by document and position. In a document with pages it never crosses from one to the next, and says which one it comes from. One that goes on with a table may repeat its headings.
_Avoid_: chunk (outside the code), paragraph

**Citation**:
Words quoted in an answer together with the segment they come from, checked by the program. When only the document is named, the program looks for the segment. The name of a document without quoted words is a mention, not a citation.
_Avoid_: reference, link, footnote

**Supporting citation**:
A citation of a value in a table whose extract, the words quoted with the headings of their table, holds the value on the row of its heading and the heading of its column. One of the right document without them is a citation, but not a proof of the value.
_Avoid_: valid citation (that is one that holds: its words are in the segment), correct source

**Reading**:
Turning a document or an image into text IRIS can use, together with where it comes from and what it cost. It is **textual** when it takes the text written in the file, with its ruled tables rebuilt, **visual** when a model looks at the page and transcribes it, **automatic** when a declared rule chooses between the two.
_Avoid_: extraction (outside the code), OCR, parsing

**Ruled table**:
A table of a document whose cells are parted by drawn lines, so that the program can tell row and column of each value without a model. One with merged cells is ruled, but is not rebuilt.
_Avoid_: grid, structured table, table (alone, when the borders matter)

**Attachment**:
A file the person gives together with a request. IRIS may read it in that conversation and later, but it is not among the documents it searches.
_Avoid_: upload, document (that is one IRIS may search), media

**Workspace**:
The folder of one owner where IRIS puts the files it produces. Its tools cannot leave it, whatever path the model asks for. The files stay until the person deletes them.
_Avoid_: attachments (that is what the person gives), documents folder (that is what IRIS searches), sandbox

**Created document**:
A PDF or DOCX that IRIS wrote in the workspace because the person asked for it. It is not among the documents IRIS searches, so IRIS never cites itself as a source.
_Avoid_: document (alone), export, report, attachment

## Memory

**Memory**:
One event, decision or detail IRIS chose to keep from a conversation, with its kind, its origin and when it was written. It outlives the conversation and reaches the model only when IRIS looks for it.
_Avoid_: note (that is what the person asked to write down), history, log

**Profile**:
What is always true of the person: preferences, people they know, stable facts. It is part of every context, as data marked with its origin, never as an instruction.
_Avoid_: settings, mode (that is how IRIS behaves), account

**Recall**:
Looking for memories that answer a query: a few, the most relevant first, the more recent first among equals.
_Avoid_: search (that is the web's), load

**Owner**:
The person a memory, a profile or a record belongs to. The program sets it when it starts; IRIS never chooses it.
_Avoid_: user id (in prose), account, mode

**Checkpoint**:
What is saved of a conversation so that the same one can be taken up again, also by another program: its messages as IRIS had them in context, its archive and what the person saw. A new conversation never receives it.
_Avoid_: memory, backup, snapshot, session

## Models

**Gateway**:
The single boundary between IRIS and language models: one common interface that the rest of IRIS knows, never a specific vendor.
_Avoid_: client, wrapper, adapter

**Provider**:
A concrete implementation of the Gateway for one model vendor, translating messages and responses to and from that vendor's format.
_Avoid_: backend, vendor (in code)

**Canonical response**:
A model's answer normalized into one vendor-independent shape: text content, tool requests, token usage and finish reason.
_Avoid_: raw response, completion

**Live run**:
A run against a real model, kept apart from the tests, whose outcome is always recorded, failures included.
_Avoid_: integration test, e2e

**Attempt**:
One call to the model made to obtain data in a declared shape, together with the outcome of its validation; a failed one is followed by another that carries the error, up to a limit.
_Avoid_: retry (when counting), try
