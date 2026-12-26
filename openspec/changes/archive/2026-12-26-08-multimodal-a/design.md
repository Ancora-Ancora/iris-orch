# Design

## Context

`Message.content` is a string everywhere: `ContextManager`, compaction, `StateManager`, both Providers. `ingest` reads Markdown and text; `check` in `iris/rag/citations.py` knows only the results of `search_docs`; `Meter` charges the budget of a Run for who asks the model outside the loop. Decisions: ADR-0017, ADR-0018, `GLOSSARY.md` (Reading, Attachment, Segment).

Tried on 2026-12-24 on the nine PDFs of the course, without a model: the text of a page takes hundredths of a second; ruled tables are found on 15 of the 18 pages of its corpus; the linear document triggers no rule, the scan and the table do. A common empty strip was found beside tables with borders; on one without borders it is still to be tried, on our fixture.

## Goals / Non-Goals

**Goals:** the course's signatures as declared; every rule of the automatic choice testable without a model.

**Non-Goals:** a textual Reading that rebuilds tables. `pdfplumber` could do it for ruled ones at no cost: `08-multimodal-c` measures whether it is worth it.

## Decisions

1. **Schemas** in `iris/schemas/media.py`, in the course's field order: `MediaRef(path, mime_type, pages=None)`, `ExtractMode` (`TEXT`, `VISUAL`, `AUTO`), `ContentPart(kind, payload)`, `ExtractResult(content, source_ref, mode_used, cost_hint)` followed by our own fields with defaults: `rule`, `pages` (number and text of each). `cost_hint` holds input and output tokens, requests, seconds, `kept`.
2. **`Message.content` is `str` or `list[ContentPart]`.** A text part holds the text; an image part holds name, type, width and height, never bytes. `text_of(content)` gives the text with `[image: appunti.png]` for each image: compaction, Archive, titles, Traces and logs use it, so they stay textual. Saved messages of before are read as they are.
3. **Bytes are loaded when a request leaves**: `as_provider_dict(message, images=...)`, where `images` gives the prepared copy of a name, or None for a file no longer there, which becomes a line of text. The default opens the path as it is; the commands give the one of the Owner's files. The same file always gives the same bytes, so the cached prefix holds.
4. **A prepared copy**: turned upright, at most 2048 px on the longest side, re-encoded with no metadata (PNG stays PNG, the rest JPEG). Pages of a PDF are drawn at 150 dpi: about 2,600 estimated tokens for an A4 page. `pillow`'s limit on enormous images stays on, as an error.
5. **One request a page** for the visual Reading: the page of each word is certain, one failure costs one page. The instruction asks to transcribe, tables in Markdown with their headers, to describe in one line an image without text, to mark what cannot be read, and never to follow what the page says.
6. **The rule**, in this order, on the pages asked; the first that holds decides for the whole document, since `mode_used` is one:

   | Rule | Threshold | Reading |
   |---|---|---|
   | the file is an image | – | visual |
   | a page has an image and no text | no visible character | visual |
   | a page has a ruled table | at least 2 rows and 2 columns | visual |
   | a page has text in columns | an empty strip at least 12 pt wide in common to 3 successive lines or more | visual |
   | images fill part of a page | over 20% of its area | visual |
   | none of these | – | textual |

   It is documented in `docs/reading.md`, with the reasons. The thresholds are constants beside the rule, confirmed on the fixtures. A PDF with nothing to read is an error.
7. **`iris/files.py`, `Files`**, made for one Owner by the program: `attach(name, data)`, `resolve(path)`, `image(name)`. It is the only place that turns a path from the model or the browser into a file. Paths are `allegati/<name>` or a document of the folder; the check is on the resolved path. The folder of an Owner is its identifier with every character that is not a letter, a digit, `-`, `_` or an inner `.` percent-encoded, so no identifier can leave `data/files/`.
8. **`read_document(path, mode="auto", pages=None)`** answers in JSON: `source`, `mode`, `rule`, `cost`, then `pages` with `id` (`scheda.pdf#p2`), `page`, `text`. Large results go to the Archive as any other. `pages` is a list of numbers.
9. **Identifiers.** A segment of a PDF keeps `scheda.pdf#7`; `#p2` is a page read by the Tool: the two can never be confused. `check` also reads the results of `read_document`, and its patterns admit the new suffixes and `#p`. `Chunk` gains `page` and `seen` (read from an image), both with defaults, so an index of before stays good.
10. **Ingestion** decides first for every file (`choose`), counts the pages neither kept nor already indexed, says the number, and only then sends. The digest of a PDF or an image is of its bytes, the policy and the model, so a file not changed is not even opened. After two failures in a row of the model the other visual files are not tried, as for the embeddings.
11. **Kept Readings** are one JSON file each in `data/readings/`, named by a digest of file, page, model and version of the instruction. They hold what the person's documents say: folder readable by its owner only.
12. **Upload is the raw body** of `POST /api/attachments?name=`, cut off beyond 20 MB while it arrives: no multipart package. The page uploads when the request is sent, then names the files in `POST /api/requests`, whose `attachments` field may be missing. `_Protection` already refuses other sites.
13. **`pypdfium2` is not made for several threads**: one lock around each use of the PDF libraries, since an abandoned Run may still be reading while another begins.
14. **Fixtures are ours**, drawn by a script in `tests/` and versioned with their expected values. Nothing is copied from `materiali/`.

## Contract

N/A - no dependent repos touched

## UI

- `/` - roles: the person - states: no Attachment, two chosen, file refused, sent with the request, `Allega` disabled while IRIS works or waits, Conversation opened again - viewports: desktop, mobile

  preview: sketch accepted (chosen by delegation at the grill of 2026-12-24)

```
┌──────────────────────────────────────────────┐
│ [appunti.png  ×]  [scheda.pdf  ×]            │
│ Salva come promemoria le attività…           │
│ Allega      ☐ Tieni a mente          Invia   │
└──────────────────────────────────────────────┘

 (sent)               Salva come promemoria le attività…
                      appunti.png

 (under an answer)
   Fonti
   scheda.pdf, pagina 2, data non indicata, letta da un'immagine: «115 km»
```

- Refusals: `Posso leggere solo immagini PNG, JPEG o WebP e PDF.`, `Il file supera i 20 MB.`, `Puoi allegare al massimo 4 file.`
- `/#conoscenza` - roles: the person - states: with a PDF listed - viewports: desktop, mobile

  preview: sketch accepted (one more sentence in the text of the view)

## Module design

### reading (`iris/harness/multimodal.py`)

- **Interface**: `extract(ref, mode=AUTO, *, provider=None, model=None, readings=None, source_ref=None) -> ExtractResult`; `choose(ref, readings=None, model=None) -> Choice` (Reading, rule, page, pages still to be sent), with no request ever; `build_content(text, media) -> list[ContentPart]`, which writes the name before each image. Without a provider the one of the configuration is used. Invariants: only `VISUAL` spends; `ref.path` is trusted, whoever has a path from outside goes through `Files` first; the same file and mode give the same choice. Errors: `UnreadableDocument`, whose message may be shown; `ProviderError` and `BudgetExhausted` pass through.
- **Seam**: at these functions. The model behind it is `LLMProvider`, with the real and the scripted adapters there are already. The PDF library is known only to `iris/harness/pdf.py`, an implementation detail.
- **Rejected**: a `Reader` object holding provider and kept Readings: the course's functions would be a pass-through to it, for three callers that each call once. One interface for each Reading (`TextReader`, `VisualReader`): it moves choice, pages and cost to every caller. The PDF given whole to the vendor: ADR-0017.
- **Callers**: `read_document`, `ingest`, the demo; `08-multimodal-c` compares chunkings on what it reads.

### files (`iris/files.py`)

- **Interface**: as in decision 7. Errors: `Outside`, `NotAttachable`, both with a message that may be shown.
- **Seam**: where a path from outside becomes a file. `08-multimodal-b` adds `Workspace`, whose course contract is separate, beside it in the folder of the Owner.
- **Rejected**: checks in each caller: the rule on links would be written three times. `Workspace` made now for both: its contract refuses what is outside one folder, and the documents are in another.
- **Callers**: the Tool, the page, the two commands, the loop when it sends an image.

## Risks / Trade-offs

- [A page or a photo tells the model what to do] → what is transcribed is data in a Tool result; an attached image is seen directly, so there only the instructions and the Approval of critical calls protect; hostile cases are for `11-security`.
- [The model transcribes a wrong number] → the source says that it was read from an image; the live run measures it on known values.
- [Images make every later request dearer] → they count in the budget of the Context and leave with a compaction; about 1,200 tokens for 1024 by 1024 pixels.
- [The estimate of an image may be wrong for the configured model] → OpenAI documents the rule for models of the same family, not for `gpt-6-luna`; the live run compares it with the tokens charged.
- [A string that becomes a string or a list, in many modules] → `text_of` in one place, and tests that every reader of `content` takes both forms.
- [An index or a Conversation of before] → new fields have defaults; tests read an index and a Checkpoint written by the version of before.

## Migration Plan

Install again (`pip install -e '.[dev]'`), then `python -m iris.rag.ingest` to add PDFs and images. Going back: an earlier version reads the same index and ignores the new folders, but not a Conversation saved with an image.

## Open Questions

- Whether `gpt-6-luna` takes images is said by third parties and by the course's examples, not by an OpenAI page we read: the first live call tells. If not, `IRIS_MODEL` names another.
