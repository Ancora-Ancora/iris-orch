# Proposal

## Why

IRIS reads only Markdown and plain text: a photo of notes or a PDF with a table is of no use to it. For each document it must be chosen, for a stated reason, whether to take its text or to look at it, since quality, cost and time differ. Source: `materiali/L15-materiali/spec-08_multimodal.md` (R1–R7; AC1–AC6), first of three slices. Per ADR-0017 and ADR-0018.

## What Changes

- A request may hold text and images together, on both Providers.
- Two Readings of a document, textual and visual, and an automatic choice by a documented rule, each with its cost.
- A read-only Tool `read_document`, on the documents and the Attachments of the Owner only.
- PDFs and images are indexed with the other documents; a Citation says the page and whether it was read from an image.
- Attachments: `Allega` in the page, `--allegato` in `iris.agent_hello`, `/attach` in `iris.chat`.
- `iris.demo_multimodale`, without a key.

## Capabilities

### New Capabilities
- `reading`: the two Readings, the automatic choice, the cost, the Tool and its perimeter
- `attachments`: files the person gives with a request, where they stay and who reaches them

### Modified Capabilities
- `knowledge`: PDFs and images among the documents, page of a segment, date in the name of the file, citations of a page
- `llm-gateway`: messages with text and images
- `context`: images in the Context, their estimate, what reductions leave of them
- `saved-conversations`: a Checkpoint names its Attachments
- `tools`: `read_document` in the agent loop; origin in notes and reminders
- `structured-output`: data from an image
- `configuration`: folders of the Attachments and of the kept Readings
- `cli`: options to attach, limit of the index command, demo
- `web-app`: `Allega`, Attachments of a request, page in the sources

## Impact

- Code repo `app` only; new dependency `pdfplumber`, with `pypdfium2` and `pillow` (ADR-0017). No contract changes between repos; `AgentRun` unchanged.
- Indexing may now spend on the model, not only on embeddings.
- Out of scope: the working folder and generated documents (`08-multimodal-b`); measuring how to cut tables, and citations that support a value (`08-multimodal-c`); audio, video, HEIC, OCR on this computer; thumbnails in the page; indexing an Attachment from the page.
