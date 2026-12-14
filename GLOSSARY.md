# IRIS

IRIS is a personal and office agentic assistant: it takes requests in natural language, decides the steps, acts through tools, remembers what matters about the person it works for and says when it does not know.

## Language

**Identity**:
The versioned file (`SOUL.md`) that states who IRIS is: its tone, behavioural rules and boundaries, loaded into the system prompt of every conversation. It orients the model; it does not enforce anything.
_Avoid_: persona, system prompt, soul

**Mode**:
One of the two configurations of the same IRIS core, **personal** or **professional**, differing only in identity and enabled capabilities, never in code, user memory or safety rules.
_Avoid_: profile (when meaning the mode itself), personality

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
