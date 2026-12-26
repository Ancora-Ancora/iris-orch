# Tasks

## 1. app: contents and Readings

- [x] 1.1 [app] Write `iris/schemas/media.py`, the image parts in both Providers, `text_of`, the preparation of an image and `build_content`; add the dependency; draw the fixtures with their expected values; verify with `tests/test_media.py` and the tests of the two providers
  Covers: Text and images in a message / Parts sent to OpenAI
  Covers: Text and images in a message / Parts sent to Claude
  Covers: What leaves of a photo / Photo with a place
  Covers: Data from an image / Attempt after an error
- [x] 1.2 [app] Write `iris/harness/pdf.py`, `extract`, `choose`, the kept Readings and `docs/reading.md`; verify with `tests/test_multimodal.py`, on a scripted model
  Depends on: 1.1
  Covers: Two Readings of a document / Table looked at (AC2)
  Covers: Two Readings of a document / Textual Reading sends nothing
  Covers: Two Readings of a document / Reading a file does not have
  Covers: Automatic choice / Linear and structured (AC3)
  Covers: Automatic choice / Scan
  Covers: Automatic choice / Table without borders
  Covers: Origin of what is read / Pages kept apart
  Covers: Cost of a Reading / Reading and cost (AC5)
  Covers: Visual Readings kept / Read again
  Covers: Visual Readings kept / Interrupted half-way

## 2. app: files, Tool and Context

- [x] 2.1 [app] Write `iris/files.py` and the two settings; verify with `tests/test_files.py`
  Depends on: 1.1
  Covers: Attachments of a request / Not what it says
  Covers: Where Attachments stay / Same name, other content
  Covers: Where Attachments stay / Name that is a path
  Covers: Where Attachments stay / Owners apart
  Covers: Folders of files and Readings / Folder chosen
- [x] 2.2 [app] Write `read_document` and offer it in the agent loop, with its Citations and the origin asked of notes and reminders; verify with `tests/test_read_document.py` and `tests/test_search_docs.py`
  Depends on: 1.2, 2.1
  Covers: Documents read by a Tool / Through the registry (AC6)
  Covers: Documents read by a Tool / Too many pages to look at
  Covers: Documents read by a Tool / File that cannot be read
  Covers: Perimeter of the Tool / Outside
  Covers: Cost of a Reading / Budget used up
  Covers: Initial tools / Risk levels match the effects (AC2)
  Covers: Initial tools / Reading tool only in the agent loop
  Covers: Citations that can be checked / Page read by the Tool
  Covers: Citations that can be checked / Citation that holds (AC3)
  Covers: Citations that can be checked / Citation made up
  Covers: Citations that can be checked / Nothing found (AC6)
  Covers: Citations that can be checked / Only the document is named
  Covers: Citations that can be checked / Only the document is named, and it does not hold
  Covers: Citations that can be checked / Document mentioned
- [x] 2.3 [app] Carry images through the loop, the `ContextManager`, compaction, Restart and Checkpoints; verify with the tests of the Context and `tests/test_context_images.py`
  Depends on: 2.1
  Covers: Token estimate / Estimate of a text
  Covers: Token estimate / Estimate of an image
  Covers: Images in the Context / Question on an image sent before
  Covers: Images in the Context / Image after a compaction
  Covers: Images in the Context / Images over the budget
  Covers: Attachments of a saved Conversation / Taken up again with its image
  Covers: Attachments of a saved Conversation / File deleted meanwhile
  Covers: Attachments of a saved Conversation / Saved before the Attachments
  Covers: Attachments of a request / Image used in an answer (AC1)

## 3. app: knowledge

- [x] 3.1 [app] Index PDFs and images, with page, date in the name, count of the pages before sending and `--max-pages`; verify with `tests/test_ingest.py` and `tests/test_ingest_media.py`
  Depends on: 1.2, 2.2
  Covers: Ingestion of documents / Missing path (AC7)
  Covers: Ingestion of documents / No paths
  Covers: Ingestion of documents / Indexed again
  Covers: Ingestion of documents / No longer a document that can be read
  Covers: Ingestion of documents / Embeddings that cannot be had
  Covers: PDFs and images among the documents / PDF found and cited (AC4)
  Covers: PDFs and images among the documents / Model that cannot be reached
  Covers: PDFs and images among the documents / Nothing changed
  Covers: Dates of documents / Declared, missing, wrong (AC14)
  Covers: Dates of documents / Limit on the date (AC15)
  Covers: Date in the name of a file / Name with a date
  Covers: Read from an image / Citation of a scan
  Covers: Index command / Document taken away
  Covers: Index command / Pages to look at
  Covers: Index command / Too many pages

## 4. app: commands and page

- [x] 4.1 [app] Add `--allegato` and `/attach`, write `iris/demo_multimodale.py` and the live test of the Reading; update `README.md` and `CLAUDE.md`; verify with the tests of the two commands and of the demo; the live run only with the person's consent, recorded in `docs/live-runs.md`
  Depends on: 2.2, 2.3
  Covers: Attaching from the terminal / Photo with a request
  Covers: Attaching from the terminal / Attached in the chat
  Covers: Attaching from the terminal / File missing
  Covers: Attachments of a request / PDF attached
  Covers: Origin of a note or a reminder / From a photo to reminders
  Covers: Reading demo without a key / Without network
  Covers: Live run of the Reading / Recorded outcome (AC1, AC2)
- [x] 4.2 [app] Turn on `Allega` in the page, with the upload, the names in the request and the page in the sources; verify with the tests of server and view and scripts in the browser at 1440 and 390 px
  Depends on: 2.2, 2.3, 3.1
  Covers: Attaching in the page / Chosen, removed, sent
  Covers: Attaching in the page / File refused
  Covers: Attaching in the page / Refused by the server
  Covers: Attaching in the page / Another site
  Covers: Attaching in the page / Conversation opened again
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Documents in the page / Nothing indexed
  Covers: Documents in the page / Index of another model
  Covers: Sources of an answer / One holds and one does not
  Covers: Sources of an answer / Source with a page
