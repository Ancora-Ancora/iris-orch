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

**Contact**:
One way to reach a person: a name, one channel and one address on it. A person reachable on two channels is two contacts.
_Avoid_: person, recipient, address book entry

**Mock store**:
The local, deliberately fictitious archive of notes, reminders and contacts: it starts from a known state and the same operations always give the same result.
_Avoid_: database, backend, memory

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
