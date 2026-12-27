# Tasks

## 1. app: Workspace and documents

- [x] 1.1 [app] Write `iris/workspace/workspace.py` and move the folder name of an Owner to `iris/harness/folders.py`; verify with `tests/test_workspace.py` and the unchanged `tests/test_files.py`
  Covers: Workspace of an Owner / Made when needed
  Covers: Workspace of an Owner / Owner whose identifier looks like a path
  Covers: Paths that cannot leave / Paths that lead outside (AC7)
  Covers: Paths that cannot leave / Step back that would stay inside
  Covers: Paths that cannot leave / Path that is fine
  Covers: Paths that cannot leave / Two Owners (AC8)
  Covers: Nothing is replaced / Name taken by a link that leads nowhere
  Covers: Nothing is replaced / Disk full
  Covers: Mark of a Workspace / First document
  Covers: Mark of a Workspace / Name of the mark already taken
- [x] 1.2 [app] Write `iris/harness/typeset.py` with the two writers, add the three dependencies, the DejaVu 2.37 fonts with their licence and the package data; verify with `tests/test_typeset.py`, which reads the text back from both formats, and by looking at the pages of the fixture with every element
  Covers: What is drawn / Every element in both formats
  Covers: What is drawn / Two numbered lists
  Covers: What is drawn / Markdown not drawn
  Covers: Nothing named in the text is opened / Hostile text
  Covers: Characters a PDF cannot hold / Character refused
  Covers: Characters a PDF cannot hold / Same text in a DOCX
  Covers: Look and properties / Properties
  Covers: Characters nobody sees / Invisible character
- [x] 1.3 [app] Write `crea_documento` in `iris/tools/documents.py`, offer it in `agent_hello`, `chat` and `web`, list the Created documents with the effects; update the budgets of tests and demos set to the token, `README.md` and `CLAUDE.md` (contracts, dependencies, the Italian name of the Tool); verify with `tests/test_documents.py`, `tests/test_effects.py` and the tests of the three commands
  Depends on: 1.1, 1.2
  Covers: Read-only view / Write on the view (AC9)
  Covers: Document from Markdown / Both formats (AC10)
  Covers: Document from Markdown / Owner not in the schema of the documents
  Covers: Name of a document / Extension added
  Covers: Name of a document / Extension of the other format
  Covers: Name of a document / Name that leads outside (AC7)
  Covers: Name of a document / Hidden name
  Covers: Same name / Second document with the same name (AC11)
  Covers: Limits of a document / Nothing to write
  Covers: Limits of a document / Layout that fails
  Covers: Not a source / Created, then searched
  Covers: Not a source / Folders one inside the other
  Covers: Not a source / Folder of the person with the same name
  Covers: Not a source / Documents folder that is a Workspace
  Covers: Initial tools / Risk levels match the effects (AC2)
  Covers: Initial tools / Reading tool only in the agent loop
  Covers: Created documents at the terminal / Document of a run
  Covers: Created documents at the terminal / Document refused
  Covers: Created documents at the terminal / Document created from the page

## 2. app: demos and page

- [x] 2.1 [app] Add `cartella` and `documenti` to `iris/demo_multimodale.py` and to the commands in `README.md` and `CLAUDE.md`; verify with `tests/test_demo_multimodale.py`
  Depends on: 1.3
  Covers: Workspace and documents demos without a key / Five paths
  Covers: Workspace and documents demos without a key / Two documents and a refusal
  Covers: Workspace and documents demos without a key / No argument
- [x] 2.2 [app] Turn on `File` in the page: the view, the download, the Created documents under an answer, the sentences of the step, the request of `iris.demo_pagina`; verify with the tests of server, view and demo and scripts in the browser at 1440 and 390 px
  Depends on: 1.3
  Covers: Files of the Workspace in the page / No files yet
  Covers: Files of the Workspace in the page / Files listed
  Covers: Files of the Workspace in the page / More than 200
  Covers: Files of the Workspace in the page / Created while the view is open
  Covers: Files of the Workspace in the page / Part that cannot be read
  Covers: Download of a file / Downloaded
  Covers: Download of a file / Path that leads outside the Workspace
  Covers: Download of a file / Asked under another name of the host
  Covers: Created documents under an answer / Document under the answer
  Covers: Created documents under an answer / Document not created
  Covers: Created documents under an answer / Deleted since
  Covers: Entries not yet available / Entry chosen before its time
  Covers: Entries not yet available / Read by assistive technology
  Covers: Views of the page / Back to the Conversation
  Covers: Views of the page / View brought up to date
  Covers: Views of the page / Unknown address
  Covers: Page demo without a key / Demo without credentials
  Covers: Page demo without a key / Demo answer follows the decision
