# 08-multimodal-a Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task in the session (the way the person chose), with one fresh reviewer at the end. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** IRIS reads images and PDFs, by their text or by looking at them, for a stated reason and at a stated cost, and takes them as Attachments of a request.

**Architecture:** `Message.content` becomes text or a list of `ContentPart`; bytes are loaded only when a request leaves. `iris/harness/multimodal.py` reads documents behind `extract`; `iris/files.py` is the only place that turns a path from outside into a file. Tool, ingestion, commands and page are callers of the two.

**Tech Stack:** Python 3.13, `pdfplumber` (brings `pypdfium2`, `pillow`), pytest; plain JS in the page.

**Spec:** `openspec/changes/08-multimodal-a/proposal.md`, `specs/`, `design.md` (binding; decisions are cited below as D1–D14), ADR-0017, ADR-0018.

## Global Constraints

- Worktree of every task: `.worktrees/08-multimodal-a/app`, branch `change/08-multimodal-a`. Commit message: `<bd-id> 08-multimodal-a: <summary>`.
- Everything in English, but what the person reads in the page (`iris/web/texts.py`, `index.html`, `iris/demo_pagina.py`).
- Tests never use the network. Live runs only with the person's consent, recorded in `docs/live-runs.md`.
- Fixed names: `MediaRef(path, mime_type, pages)`, `ExtractMode TEXT|VISUAL|AUTO`, `ExtractResult(content, source_ref, mode_used, cost_hint)`, `ContentPart(kind, payload)`, `build_content(text, media)`, `extract(ref, mode)`, `Agent.invoke` unchanged. `AgentLoop.run(user_message)` keeps its one argument, which may also be a list of parts.
- New runtime dependency: `pdfplumber>=0.11.10,<0.12`; `pillow>=12` declared too, since it is imported by us.
- Limits: 4 Attachments of 20 MB; copies of at most 2048 px; pages at 150 dpi; 10 pages looked at a call; 50 pages an ingestion.
- Nothing is read from or copied from `materiali/`.
- A test is written and seen failing before its code. Full suite: `suite.sh` (six parallel parts), sum equal to `--collect-only`.

## Review Focus

1. A picture whose first bytes are right and whose rest is cut or damaged: refused when attached, never found out in the middle of a Run (Task 3).
2. A picture in an unusual form (palette with transparency, CMYK JPEG, animated WebP, 1x1): a copy the vendors accept, or a clear refusal (Task 1).
3. A page transcribed only in part (`finish_reason` length) or with a blank answer: an error of that page, never kept as if it were whole (Task 2).
4. Names with spaces, accents, `#` or brackets, `appunti (1).png`: attached, read, indexed and cited like the others (Tasks 3, 4, 6).
5. The person changes the files in the box, or presses Invio again, while the files are still going up: what is sent is what was there at the first press, once (Task 8).

---

### Task 1: [iris-aex.15.1] Messages with images

**Files:** Create `iris/schemas/media.py`, `iris/harness/images.py`, `iris/harness/multimodal.py` (only `build_content`), `tests/draw_fixtures.py`, `tests/fixtures/media/*`, `tests/test_media.py`. Modify `iris/schemas/context.py`, `iris/harness/tokens.py`, `iris/harness/gateway.py` (docstring), both providers, `pyproject.toml`. Test also: `tests/test_openai_provider.py`, `tests/test_anthropic_provider.py`, `tests/test_parse_with_retry.py`.

**Interfaces (produces):**
- `media.py`: the four records of D1; `ContentPart("text", str)`; `ContentPart("image", {"name", "mime_type", "width", "height"})`; `Content = str | list[ContentPart]`; `text_of(content) -> str` (parts joined by a line break, an image as `[image: <file name>]`); `IMAGE_TYPES = {"image/png", "image/jpeg", "image/webp"}`; `PageText(number, text)`; `Cost(input_tokens, output_tokens, requests, seconds, kept)`.
- `images.py`: `Prepared(data: bytes, mime_type, width, height)`; `prepare(data: bytes) -> Prepared`; `kind_of(data: bytes) -> str | None`, the type by its first bytes, PDF included; `BadImage(Exception)`; `open_image(name) -> Prepared | None`, the default `images`.
- `context.py`: `Message.content: Content`; `as_provider_dict(message, images=open_image)`. A neutral message holds text, or a list of `{"type": "text", "text"}` and `{"type": "image", "mime_type", "data": bytes}`; a file no longer there is the text `[image: x.png is no longer there]`.
- `tokens.py`: `image_tokens(width, height)`; `message_tokens` takes both forms.
- `multimodal.py`: `build_content(text, media: list[MediaRef]) -> list[ContentPart]`: the text, then for each image a text part `[image: x.png]` and the image part, whose name is the path given. With an image that has its label before it, `text_of` names it once.

- [ ] **Step 1: Fixtures.** `tests/draw_fixtures.py` draws, always the same: `appunti.png` (three tasks written large), `tabella.png` and `tabella.pdf` (ruled, 2 rows by 3 columns of values), `lineare.pdf` (2 pages of text), `scansione.pdf` (3 pages, one image each, no text), `senza-bordi.pdf` (columns, no lines), `figura.pdf` (text and an image over a fifth of the page), and `expected.json` with the tasks and the six values. PDFs are written by a small function of the script (text with Helvetica, lines, images), so no new package is needed. The files are versioned; a test draws `lineare.pdf` again and compares its bytes.
- [ ] **Step 2: Failing tests** in `tests/test_media.py`:
  - `text_of([text "ciao", image "a/appunti.png"]) == "ciao\n[image: appunti.png]"`; `text_of("x") == "x"`.
  - `image_tokens(1024, 1024) == 1229`; the estimate of a text is unchanged.
  - `prepare` of a 4000x3000 JPEG with orientation 6 and GPS data: 1536x2048, `getexif()` empty, the input untouched; the same bytes twice give the same bytes; a PNG stays PNG; a palette PNG with transparency, a CMYK JPEG, an animated WebP and a 1x1 picture give one that opens again in RGB or RGBA; half of a PNG, a text and an image beyond the limit of `pillow` raise `BadImage`.
  - `as_provider_dict` of a message whose file was deleted has the text that says so.
  - Both providers: a message with a text and a PNG gives, in one message and in order, `{"type":"input_text","text"}`, `{"type":"input_image","image_url":"data:image/png;base64,..."}` for OpenAI and `{"type":"text"}`, `{"type":"image","source":{"type":"base64","media_type","data"}}` for Claude; every test of before on the text form still passes.
  - `parse_with_retry` with an image message: the second request holds the image and the error, and the object is returned.
- [ ] **Step 3: Run them:** `.venv/bin/python -m pytest -q tests/test_media.py tests/test_openai_provider.py tests/test_anthropic_provider.py tests/test_parse_with_retry.py`. Expected: the new ones fail for missing names only.
- [ ] **Step 4: Implement**, run again: all pass, then the full suite.
- [ ] **Step 5: Commit** `iris-aex.15.1 08-multimodal-a: messages with images`

### Task 2: [iris-aex.15.2] The two Readings and the choice

**Files:** Create `iris/harness/pdf.py`, `docs/reading.md`, `tests/test_multimodal.py`. Modify `iris/harness/multimodal.py`.

**Interfaces:**
- Consumes: Task 1.
- Produces in `pdf.py`, the only user of the PDF libraries, every entry under one lock (D13): `open_pdf(data) -> Pdf` with `.count`, `.page(n) -> PageLook(text, tables, columns, image_share, has_image)`, `.draw(n) -> bytes` (PNG, 150 dpi); `BadPdf`.
- Produces in `multimodal.py`: `extract` and `choose` as in *Module design*; `Choice(mode, rule, page, to_send)`, where `to_send` are the pages not kept; `Readings(folder).get(key)`, `.put(key, text, usage)`; `UnreadableDocument`; `INSTRUCTION`, `INSTRUCTION_VERSION = 1`; `media_ref(path, pages=None) -> MediaRef`, the type by content, else by suffix for text.

- [ ] **Step 1: Failing tests** in `tests/test_multimodal.py`, with `ScriptedProvider`:
  - visual on `tabella.pdf` with a scripted Markdown table: the six values of `expected.json` in the content, one request for the page, whose user message holds the instruction and one image; `mode_used is VISUAL`, cost with the scripted tokens and `requests == 1`.
  - textual on `lineare.pdf`: its text, zero tokens, no request; on `appunti.png`: `UnreadableDocument` with `visual` in the text; visual on a Markdown file: the same with `text`.
  - the rule, for each fixture: `lineare` textual; `appunti` "image"; `scansione` page 1 "no text"; `tabella` "table"; `senza-bordi` "columns"; `figura` "images". `choose` sends no request. A justified paragraph and a bulleted list drawn in the test are textual.
  - `pages=[2, 3]` of `scansione.pdf`: two requests, texts numbered 2 and 3. Page 9 of 3, a damaged file, one with a password (written by the script), an empty page: `UnreadableDocument` with the reason.
  - kept: the second Reading, also of a copy with another name, has no request and `kept`; another model asks again; an error on the third page leaves two kept, and the next Reading asks one page; a file of `Readings` that is damaged counts as missing; the folder has mode 0700.
  - a `finish_reason` of `length`, or a blank answer: `UnreadableDocument` that names the page, and nothing kept for it.
- [ ] **Step 2: Run them, see them fail. Step 3: Implement** D5, D6, D11. Columns: words of successive lines, an empty strip of 12 pt or more in common to at least 3 lines, with words on both sides in each. **If a threshold does not hold on `senza-bordi.pdf` or on the prose fixtures, it changes in D6 too, with a ruling.**
- [ ] **Step 4:** `docs/reading.md`: the table of the rule, why each, what a visual page costs, where Readings are kept and how to delete them.
- [ ] **Step 5: Run** the file, then the suite. **Commit** `iris-aex.15.2 08-multimodal-a: two Readings, chosen by a stated rule`

### Task 3: [iris-aex.15.3] Files of the Owner

**Files:** Create `iris/files.py`, `tests/test_files.py`. Modify `iris/config.py`, `.env.example`, `tests/conftest.py` (both folders in a temporary one), `tests/test_config.py`.

**Interfaces (produces):** `Settings.files_path` (`IRIS_FILES`, `data/files`), `.readings_path` (`IRIS_READINGS`, `data/readings`). `Files(root, owner, docs=None)`; `open_files(settings) -> Files`; `.attach(name, data) -> str` (the name it has now), `.attach_file(path) -> str`, `.resolve(path) -> Path`, `.image(name) -> Prepared | None`, `.content(text, names) -> Content` (text alone without names; images through `build_content`, with the name as it is kept; for a PDF the line `[attached: scheda.pdf; read it with read_document, path "allegati/scheda.pdf"]`). `Outside`, `NotAttachable(message, code)` with code `type`, `size`, `count` or `missing`. `MOST = 4`, `LARGEST = 20_000_000`.

- [ ] **Step 1: Failing tests:** two `appunti.png` that differ give `appunti.png` and `appunti-2.png`, the same content again gives the first name; `../../fuori.png` is kept as `fuori.png`; hidden characters, an empty name and `.` get a good name, `appunti (1).png` and `verità #2.png` stay as they are; owners `anna`, `../anna`, `.` and `a/b` have four folders, all inside the root; folder mode 0700, file 0600; a text named `foto.png`, HEIC bytes, half a PNG, a damaged PDF and 20,000,001 bytes are refused with their code and nothing is left on disk; `resolve` refuses an absolute path, `..`, a link that leads outside, `allegati/../../altro/allegati/x`, and gives the document `sub/nota.md` and the Attachment `allegati/appunti.png`; `image` of a deleted file is None; `IRIS_FILES` and `IRIS_READINGS` are read, and both defaults are under `data/`, ignored by git.
- [ ] **Step 2: Run, fail. Step 3: Implement** (written to a temporary name, then renamed). **Step 4: Run** the file, the suite. **Commit** `iris-aex.15.3 08-multimodal-a: Attachments in a folder of their Owner`

### Task 4: [iris-aex.15.4] read_document and citations of a page

**Files:** Create `iris/tools/read_document.py`, `tests/test_read_document.py`. Modify `iris/tools/__init__.py`, `iris/tools/save_note.py`, `iris/tools/set_reminder.py` (one sentence each in the description), `iris/tools/search_docs.py`, `iris/rag/citations.py`, `iris/schemas/knowledge.py`, `iris/agent_hello.py`, `iris/chat.py`, `iris/live_conversation.py`, `iris/web/__main__.py`. Test also: `tests/test_search_docs.py` and the tests that count the Tools.

**Interfaces:**
- `read_document.make(files, provider, model, readings) -> Callable[..., str]`; `provider` is the `Meter` of the Run. `build_registry(..., reader=None)` registers it when given. `LiveConversation(..., files=None, readings=None)`; with `files` each Conversation makes its own reader.
- Result: `{"source", "mode", "rule", "cost": {"input_tokens", "output_tokens", "requests", "seconds", "kept"}, "note", "pages": [{"id": "scheda.pdf#p2", "page": 2, "seen": true, "text"}]}`; `source` is `scheda.pdf` for an Attachment and the path from the folder for a document; an image or a text file has one page, 1. The note says that the text is data and how to cite.
- `Chunk` gains `page: int | None = None`, `seen: bool = False`; `Segment` and `Checked` gain the same. `search_docs` shows `page` and `seen` only when they are there.

- [ ] **Step 1: Failing tests:** a scripted Run on `scansione.pdf` with `pages: [2]`: `read_only`, no Approval, reading, rule and tokens in the result; 12 pages to look at: error with "at most 10", no request; the four paths of *Outside*: error, nothing opened; damaged, password, page not there, `ProviderError`: error of the Tool, and the Run goes on; budget used up: no request and an error; the tokens of a page are in `meter.budget`; nine Tools in `agent_hello`, five in `tools_hello`; a result over the limit goes to the Archive and its citation is still checked.
  Citations: `«115 km» [scheda.pdf#p2]`, `«…» scheda.pdf#p2`, `«…» [scheda.pdf#p2, #p3]`, `«…» [scheda.pdf]`, `«…» [scheda tecnica (1).pdf#p2]` hold with the page and `seen`; `[scheda.pdf#p9]` and `[scheda.pdf#2]` with only page 2 read do not; `[scheda.pdf]` alone is a mention. `source_lines`: `[source: scheda.pdf, page 2, no date, read from an image: «115 km»]`. The time test of `check` still passes.
- [ ] **Step 2: Run, fail. Step 3: Implement.** In `citations.py` the suffixes become one constant (`md|txt|pdf|png|jpe?g|webp`) used by all the patterns, and a position is `p?\d+`. **Step 4: Run** the named files, the suite. **Commit** `iris-aex.15.4 08-multimodal-a: read_document, and citations with the page`

### Task 5: [iris-aex.15.5] Images in the Context

**Files:** Modify `iris/harness/agent.py`, `iris/harness/loop.py`, `iris/harness/context_manager.py`, `iris/harness/compaction.py`, `iris/harness/state_manager.py`, `iris/exchange.py`, `iris/accounts.py`, `iris/live_conversation.py`. Create `tests/test_context_images.py`.

**Interfaces (produces):** `AgentLoop(..., images=open_image)`, `build_agent(..., images=open_image)`; `AgentLoop.run(content: Content)`; `ContextManager.start(request: Content, *, at)`; `Accounts.pursue(loop, meter, content)`, which records `text_of`; `Exchange.attachments: tuple[str, ...] = ()`; `LiveConversation.ask(..., attachments: Sequence[str] = ())`, which raises `NotAttachable` for a name not there or more than 4.

- [ ] **Step 1: Failing tests:** the first request holds text, label and image bytes; the second Run of the Conversation holds them too, byte for byte the same; the date goes before the first text; after a compaction the request has no image and the Archive has `[image: appunti.png]`; the same after a Restart; a Protected message keeps its image in both; images alone over the budget: `error` of the budget, no request; a Checkpoint has the names and no bytes, and `resume` in another manager sends the image; with the file deleted the request says so and the Run completes; a `messages` text written by the version of before gives the same messages, and a record without `attachments` is read; the measures of reuse do not load bytes (an `images` that counts its calls); the goal in a Handoff is text.
- [ ] **Step 2: Run, fail. Step 3: Implement.** Every reader of `content` outside the providers goes through `text_of`, but the estimate. `_record` compares messages, not provider dictionaries. **Step 4: Run** `tests/test_context*.py tests/test_loop*.py tests/test_agent.py tests/test_state_manager.py tests/test_live_conversation.py`, the suite. **Commit** `iris-aex.15.5 08-multimodal-a: images stay in the Context, under its budget`

### Task 6: [iris-aex.15.6] PDFs and images indexed

**Files:** Modify `iris/rag/ingest.py`, `iris/rag/index.py`, `README.md` (index section). Create `tests/test_ingest_media.py`. Test also: `tests/test_ingest.py`, `tests/test_index_files.py`.

**Interfaces:** `ingest(paths, *, index, embeddings, policy, root, provider=None, model=None, readings=None)`; `SUFFIXES` for text, `MEDIA_SUFFIXES = (".pdf", ".png", ".jpg", ".jpeg", ".webp")`; `date_in(name) -> date | None`; `MOST_PAGES = 50`; the option `--max-pages N`.

- [ ] **Step 1: Failing tests:** a PDF of two pages indexed with a Markdown file: the segment has page 2, id `x.pdf#n`, positions go on across pages, none holds text of both, and a citation gives page 2; a scan has `seen`; again: no request, no embedding, the file not opened by the PDF library; a scan changed with the model failing: in the errors, the earlier segments still found; two failures in a row: the third visual file is not tried, the Markdown ones are; the command with a scan of 3 pages prints `3 pages are sent to the model (<model>) to be read` before the first request, and nothing about pages with none; 60 pages: exit 1, no request, the index as before, `--max-pages` in the text; `--max-pages 60` goes on; `verbale-2023-11-28.pdf` has its date, `scheda.pdf`, `x-2023-02-30.pdf` and a name with two different days none; `appunti (1).png` is found; an index written by the version of before opens and its segments have no page; `--anew` uses the kept Readings.
- [ ] **Step 2: Run, fail. Step 3: Implement** D10. **Step 4: Run** the three files and `tests/test_retriever.py`, the suite. **Commit** `iris-aex.15.6 08-multimodal-a: PDFs and images among the documents`

### Task 7: [iris-aex.15.7] Terminal, demo, live test, documents

**Files:** Modify `iris/agent_hello.py`, `iris/chat.py`, `README.md`, `CLAUDE.md`, `docs/live-runs.md` (only once run). Create `iris/demo_multimodale.py`, `tests/test_demo_multimodale.py`, `tests/live/test_live_reading.py`, fixtures of the demo in `iris/demo_files/` declared in `package-data`. Test also: `tests/test_agent_hello.py`, `tests/test_chat.py`.

- [ ] **Step 1: Failing tests:** `agent_hello --allegato appunti.png "Salva le attività"`: image and name in the first request; a scripted model that sets three reminders leaves three in the store with `appunti.png`; `--allegato scheda.pdf`: the path is in the message, and the scripted call to `read_document` reads it; a missing file, a text, five files: exit 1, one line on stderr, no request. In the chat `/attach appunti.png`: `[attached: appunti.png]` on stderr, the next request has the image, the one after adds none; a wrong file is a line and the chat goes on; a blank line does not lose what waits; the usage names the command. The demo ends with exit 0 with no key and the socket closed, and prints both Readings of the table, the rule for each file and the costs.
- [ ] **Step 2: Run, fail. Step 3: Implement. Step 4:** `README.md` (Attachments, Readings, their folders, their cost, what is sent to whom, the limit on hidden instructions) and `CLAUDE.md` (commands, settings, dependencies, contracts, `text_of`, `Files`). **Step 5:** the live test: marker `live`, reads `appunti.png` and `tabella.png` and prints tasks and values right, tokens charged beside those estimated; collected, not run. **Step 6: Run** the files, the suite, `pip wheel` and the demo from the wheel. **Commit** `iris-aex.15.7 08-multimodal-a: attach from the terminal, reading demo`

### Task 8: [iris-aex.15.8] Allega in the page

**Files:** Modify `iris/web/server.py`, `view.py`, `texts.py`, `__main__.py`, `static/index.html`, `static/app.js`, `static/style.css`, `iris/demo_pagina.py`. Test: `tests/test_web_server.py`, `test_web_view.py`, `test_web_static.py`, `test_web_knowledge.py`, `test_web_saved.py`; browser scripts in `.worktrees/08-multimodal-a/qa-ui/`.

**Interfaces:** `create_app(live, port, files=None)`; `POST /api/attachments?name=` with the raw body answers `{"name"}`, or 422 `attachment_type`, 413 `attachment_size`, cut off while it arrives; `POST /api/requests` takes `attachments: list[str] = []`, refused with 422 `attachment_count` or `attachment_missing`. Each exchange in `page()` has `attachments`; a source title is `scheda.pdf, pagina 2, data non indicata, letta da un'immagine`.

- [ ] **Step 1: Failing tests** of server and view: upload and request; type, size (also without `Content-Length`), a fifth file, a name not there; another `Origin` is 403 and the folder stays empty; a body without `attachments` works as before; a saved Conversation shows the names; the source with page and `seen`; the text of `Conoscenza`; `Allega` no longer among the entries that are off, `Impostazioni` still is.
- [ ] **Step 2: Run, fail. Step 3: Implement** the server side, then the page as in the accepted sketch: a real `<button>` that opens a hidden file input (`accept` the four types, `multiple`), names above the box with a button `Togli <name>`, checks of type, size and number before sending with the three sentences of the design. On send: the list is fixed at the press and `sending` is already true, the files go up one after the other, then the request; any refusal leaves text and files where they were.
- [ ] **Step 4: Browser**, at 1440 and 390 px, on `iris.demo_pagina`: chosen, removed, sent (the server never receives the removed one); by keyboard only; refused by page and by server; a long name; two quick presses of Invio give one request; `Allega` disabled while working and waiting; reopened Conversation; no horizontal scroll, no console errors. Screenshots looked at.
- [ ] **Step 5: Run** the named files, the suite. **Commit** `iris-aex.15.8 08-multimodal-a: Allega in the page`

---

After Task 8: the full suite, `openspec validate 08-multimodal-a --strict`, then the final review of the branch against `main` by one fresh reviewer.
