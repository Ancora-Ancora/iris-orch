# Proposal

## Why

IRIS reads documents but cannot produce one, and has no place of its own for files. Each Owner gets a Workspace, confined by the code and not by the prompt, where IRIS writes PDF and DOCX documents from Markdown. Source: `materiali/L15-materiali/spec-08_multimodal.md` (R8–R10; AC7–AC11), second of three slices. Per ADR-0019, beside the Attachments of ADR-0018.

## What Changes

- A Workspace for each Owner, `data/files/<owner>/lavoro/`: one way to resolve a path, which refuses whatever leads outside, and a read-only view.
- A Tool `crea_documento`, side effect, no Approval: it writes a Created document and never replaces a file.
- A hidden file, `.iris`, marks a Workspace: indexing and `read_document` leave out whatever is in a marked folder, wherever it is.
- The entry `File` of the page, with the files of the Workspace and `Scarica`; the Created documents under the answer that made them.
- The commands at the terminal say where each Created document is.
- `iris.demo_multimodale cartella` and `documenti`, without a key; a request that creates a document in `iris.demo_pagina`.

## Capabilities

### New Capabilities
- `workspace`: the folder of an Owner for the files IRIS produces, its confinement, its read-only view, files never replaced
- `created-documents`: PDF and DOCX documents written from Markdown

### Modified Capabilities
- `tools`: `crea_documento` in the agent loop
- `cli`: Created documents among the effects; the two demos
- `web-app`: entry and view `File`, download, Created documents under an answer

## Impact

- Code repo `app` only; new dependencies `reportlab`, `python-docx`, `markdown-it-py` (ADR-0019), and the DejaVu fonts in the package. `AgentRun`, the memory and the Approval gate do not change.
- First route of the page that serves files of the person.
- Out of scope: listing, reading, writing and deleting files by Tools, and overwriting with Approval (`09-deep-agent-skills`); comparing chunkings and citations that support a value (`08-multimodal-c`); indexing Created documents; reading them with `read_document`; deleting from the page.
