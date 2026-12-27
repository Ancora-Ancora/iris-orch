# 08-multimodal-b Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give each Owner a Workspace confined by the code, where IRIS writes PDF and DOCX documents from Markdown, told at the terminal and shown in the page.

**Architecture:** `iris/workspace/workspace.py` is the one place that resolves a path and writes a new file; `iris/harness/typeset.py` turns Markdown into bytes and knows no disk; the Tool `crea_documento` joins the two. The three commands and the page learn of a Created document from a callback of the Tool, and the page serves files only through `Workspace.resolve`.

**Tech Stack:** Python 3.12+ (3.13 venv), reportlab, python-docx, markdown-it-py, FastAPI, vanilla JS, pytest, Playwright 1.64.0.

**Spec:** `openspec/changes/08-multimodal-b/proposal.md`, `openspec/changes/08-multimodal-b/specs/` and `openspec/changes/08-multimodal-b/design.md` (the binding authority), in `/home/pc/source/repos/iris/iris-orch`. Also ADR-0018 and ADR-0019 in `docs/adr/`, and *Workspace* and *Created document* in `GLOSSARY.md`.

## Global Constraints

- Worktree of every task: `/home/pc/source/repos/iris/iris-orch/.worktrees/08-multimodal-b/app`, branch `change/08-multimodal-b`. Commit message: `<bd-id> 08-multimodal-b: <summary>`. No push, no merge.
- Python: `.venv/bin/python` (3.13). Baseline: 3094 passed, 26 deselected, about 4 minutes. Run the touched test files while working and the whole suite once before the commit.
- Tests never hit the network; live tests are never run. Tests write only in `tmp_path` or where `tests/conftest.py` points.
- Everything written in the repo is in English. Italian only in `iris/web/texts.py`, `iris/web/static/index.html`, `iris/demo_pagina.py`, example data, and the new exceptions `crea_documento`, its arguments `markdown`, `formato`, `nome`, and the folder `lavoro`.
- Course signatures, never changed: `Workspace.for_user(user_id)`, `.resolve(path) -> Path`, `.read_only() -> Workspace`, `OutsideWorkspace`; `crea_documento(markdown: str, formato: "pdf" | "docx", nome: str) -> str`. Our extras are keyword-only.
- No text that reaches the model or the page holds a path of this computer; the exceptions are the folder named in the view `File` and the full paths on standard error.
- Dependencies: `reportlab>=5.2,<6`, `python-docx>=1.2,<2`, `markdown-it-py>=4.4,<5`. Only `iris/harness/typeset.py` imports `reportlab`, `docx` and `markdown_it`, when first used.
- Never read, search or copy a reference solution: any folder `materiali/*/NN_<name>/`.
- Follow the style of the file touched: short docstrings that say why, no dead code, no speculative options.

## Review Focus

1. **Text the Markdown reader drops in silence** (seen with markdown-it-py 4.4.0: anything nested over 20 levels, table cells beyond the header, link definitions such as `[nota]: http://x.it`): it is in the document, or the document is an error. Task 2.
2. **A character written as an entity** (`&#8238;`, `&shy;`), which passes the check of the registry and would hide or reverse text: refused in both formats, with its code. Task 2.
3. **A first heading over 255 characters**, which python-docx refuses as a title: the document is made, with the title cut. Task 2.
4. **A file the person put in the Workspace whose name is not UTF-8 or that `resolve` refuses**: left out of the list; the rest of the page still works. Tasks 1 and 5.
5. **The store cannot be read at the end of a command**: the Created documents are listed all the same. Task 3.

---

### Task 1: [iris-aex.25.1] Workspace module and shared folder name of an Owner

**Files:**
- Create: `iris/workspace/__init__.py` (docstring only), `iris/workspace/workspace.py`, `tests/test_workspace.py`
- Modify: `iris/harness/folders.py` (gains `owner_folder`), `iris/files.py` (loses `_folder_name`)

**Interfaces:**
- Consumes: `private_folder(folder)` of `iris/harness/folders.py`; `load_settings().files_path`.
- Produces:

```python
# iris/harness/folders.py
def owner_folder(owner: str) -> str: ...   # the body of _folder_name, unchanged

# iris/workspace/workspace.py
FOLDER = "lavoro"
class WorkspaceError(Exception): ...            # the message may be shown and holds no path of this computer
class OutsideWorkspace(WorkspaceError): ...
class ReadOnlyWorkspace(WorkspaceError): ...
class NameTaken(WorkspaceError): ...
@dataclass(frozen=True)
class WorkspaceFile: path: str; size: int; modified: datetime   # path relative, with "/"; modified aware, local
@dataclass(frozen=True)
class Listing: files: tuple[WorkspaceFile, ...]; total: int
class Workspace:
    @classmethod
    def for_user(cls, user_id: str, *, root: Path | None = None) -> Workspace   # root: settings when None
    @property
    def folder(self) -> Path                    # absolute; may not exist
    def resolve(self, path: str) -> Path
    def read_only(self) -> Workspace
    def check_free(self, path: str) -> None     # OutsideWorkspace or NameTaken; writes nothing
    def create(self, path: str, data: bytes) -> str
    def files(self, most: int) -> Listing
```

- [ ] **Step 1: Write the failing tests** in `tests/test_workspace.py`, with `ws = Workspace.for_user("anna", root=tmp_path / "files")`:

| Test | Assertions |
|---|---|
| `test_made_only_at_the_first_write` | after `resolve("a.pdf")` and `files(10) == Listing((), 0)`, `tmp_path / "files"` does not exist; after `create("relazioni/a.pdf", b"x")`, the folders `files`, `anna`, `lavoro`, `relazioni` have mode `0o700` and the file `0o600` |
| `test_an_owner_that_looks_like_a_path` | the folder of `../altro` is under the root and differs from that of `altro` |
| `test_the_root_comes_from_the_settings` | without `root`, `folder == load_settings().files_path / "local" / "lavoro"` for `local` |
| `test_paths_that_are_refused` (parametrized) | `OutsideWorkspace` for `""`, `"  "`, `"/etc/passwd"`, `"~/x"`, `"~anna/x"`, `"a\0b"`, `"a\\b"`, `"../x"`, `"a/../../x"`, `"a/../x"`, `"\ud800"`; `str(tmp_path)` not in the message |
| `test_links_are_judged_where_they_lead` | refused: a link to a file outside, a link to a folder outside followed by `/x`, a link to another Owner's file; accepted: a link to a file inside; a loop of links is refused or stays inside, and never raises anything else |
| `test_a_path_that_does_not_exist_yet` | `resolve("relazioni/marzo.pdf") == ws.folder.resolve() / "relazioni/marzo.pdf"` and nothing is made |
| `test_two_owners` (AC8) | with a document of A, B refuses its absolute path, `../../a/lavoro/doc.pdf` and a link to it; `B.resolve("doc.pdf")` does not exist |
| `test_the_read_only_view` | resolves and lists as before; `create` raises `ReadOnlyWorkspace` and makes nothing, also when the Workspace does not exist; `read_only()` of a view is a view |
| `test_nothing_is_replaced` (parametrized: file, folder, link to a file, link that leads nowhere) | `check_free` and `create` raise `NameTaken`; what was there is the same; for the dangling link its target is not made |
| `test_a_name_taken_in_the_meantime` | with `check_free` patched to do nothing, `create` on an existing file raises `NameTaken` and the bytes are the same |
| `test_a_write_that_fails_leaves_nothing` | with the write patched to raise `OSError(ENOSPC, ...)`, `create("nuova/a.pdf", b"x")` raises `WorkspaceError` with "No space left on device" and without `str(tmp_path)`; neither `a.pdf` nor `nuova` is there |
| `test_a_name_too_long`, `test_a_file_where_a_folder_is_needed` | `create("nuova/" + "x" * 300, b"x")` and `create("a.pdf/b.pdf", b"x")` (with `a.pdf` a file) raise `WorkspaceError` and leave the disk as it was |
| `test_files_newest_first` | three files with set times (`os.utime`), one in a subfolder: order, relative path with `/`, size; `files(2)` gives two and `total == 3` |
| `test_what_is_not_listed` | hidden file, file in a hidden folder, link to a file, link to a folder, a name with a backslash, a name that is not UTF-8 (`os.fsencode` bytes `b"caff\xe8.pdf"`): `total` counts none |
| `test_a_workspace_that_cannot_be_read` | `lavoro` is a file: `WorkspaceError` from `files`, without `str(tmp_path)` |

- [ ] **Step 2:** `.venv/bin/python -m pytest -q tests/test_workspace.py` → fails with `ModuleNotFoundError: iris.workspace`.
- [ ] **Step 3: Move `_folder_name`** to `owner_folder`, body unchanged; `iris/files.py` imports it. `tests/test_files.py` passes unchanged.
- [ ] **Step 4: Write `workspace.py`.** Decisions:
  - `resolve` checks the text first, then gives `(folder / path).resolve()` if it is inside `folder.resolve()`. `OSError`, `RuntimeError` and `ValueError` of the system calls become `OutsideWorkspace`.
  - `create` and `check_free` call `resolve` to judge, but work on `folder / path` **as given**: `resolve` follows a dangling link, and writing to what it returns would make the target. `check_free` uses `os.path.lexists`.
  - `create` writes with `os.open(..., O_WRONLY | O_CREAT | O_EXCL, 0o600)`, as `_write_new` of `iris/files.py`; make that function shared in `iris/harness/folders.py` as `write_new` instead of a second copy. Folders are made one level at a time from the root with `private_folder`; after a failure the ones this call made are removed, if empty.
  - An `OSError` becomes `WorkspaceError(error.strerror)`; `FileExistsError` on the file becomes `NameTaken`, whose message names the relative path.
  - `files` walks with `os.scandir` without following links; a folder missing at the start is an empty Listing, one that vanishes is skipped, any other `OSError` is a `WorkspaceError`. A name that `resolve` would refuse on its text, or that is not UTF-8, is left out: apply the same text check, not `Path.resolve`, which would be slow on each file.
- [ ] **Step 5:** `.venv/bin/python -m pytest -q tests/test_workspace.py tests/test_files.py` → all pass; then the whole suite.
- [ ] **Step 6:** Measure `files(200)` on 2,000 files in 20 folders and put the time in the report (Task 5 calls it at each update of the page).
- [ ] **Step 7: Commit** `iris-aex.25.1 08-multimodal-b: workspace of an owner, where paths cannot leave and nothing is replaced`.

---

### Task 2: [iris-aex.25.2] Typeset module: PDF and DOCX writers, dependencies, fonts

**Files:**
- Create: `iris/harness/typeset.py`, `tests/test_typeset.py`, `iris/fonts/DejaVuSans.ttf`, `DejaVuSans-Bold.ttf`, `DejaVuSans-Oblique.ttf`, `DejaVuSans-BoldOblique.ttf`, `DejaVuSansMono.ttf`, `iris/fonts/LICENSE`
- Create: `tests/fixtures/typeset/ogni-elemento.md`, the fixture with every element
- Modify: `pyproject.toml` (dependencies; package data `"iris" = ["demo_files/*", "fonts/*"]`), `requirements.txt`
- Test: also `tests/test_web_package.py` (the five fonts and the licence are packaged)

**Interfaces:**
- Consumes: `invisible(text) -> str | None` of `iris/schemas/text.py`.
- Produces: `typeset(markdown: str, format: str, title: str) -> bytes`, `format` being `"pdf"` or `"docx"` and `title` the one used without a heading; `class NotDrawable(Exception)`, whose message may be shown. It raises nothing else.

The fonts come from the release `dejavu-fonts-ttf-2.37` of `https://github.com/dejavu-fonts/dejavu-fonts`. Unpack it in a new directory of its own; report the SHA-256 of the archive.

- [ ] **Step 1: Write the failing tests.** Helpers: the text of a PDF with `pdfplumber`, the text of a DOCX with `docx` (tests may import it).

| Test | Assertions |
|---|---|
| `test_every_element` (both formats) | each text of the fixture is in the output, in order; characters `perché € →` intact |
| `test_nothing_is_outside_the_page` | fixture plus a table of 12 columns with 60-character words, a code line of 400 characters, an address of 300, ten nested lists: in the PDF every character has `0 <= x0`, `x1 <= width`, `0 <= top`, `bottom <= height` |
| `test_headings` | DOCX: levels 1 to 6 have the styles `Heading 1` to `Heading 6`; PDF: the outline holds the six titles with their depth, also when a level is skipped (`#` then `###`) |
| `test_two_numbered_lists` | from 1 and from 5; also a list from 0. PDF: the numbers in the text; DOCX: `w:start` of the numbering each list uses, two lists never sharing a `numId` |
| `test_markdown_not_drawn` | `~~vecchio~~`, `- [ ] fare`, `<b>x</b>`, `<!-- nota -->` are there with those characters |
| `test_nothing_is_left_out` (both formats) | the word `PERSO` is in the output for: 30 nested quotes; a table row with one more cell than the header; `[nota]: http://x.it "PERSO"`; an item of a list that begins with a code block; `[a](http://x.it "PERSO")` |
| `test_nested_too_deeply` | 3,000 `>`: `NotDrawable`, no other exception |
| `test_links_and_images` | `[testo](http://x.it/a)` → `testo (http://x.it/a)`; `<http://x.it>` and `<a@b.it>` once; no link annotation in the PDF, no hyperlink relation in the DOCX; `![una foto](x.png)` → `una foto`; `![](x.png)` → `x.png` |
| `test_hostile_text` (both formats) | the Markdown of the scenario *Hostile text*, with `builtins.open`, `os.open`, `urllib.request.urlopen` and `socket.socket.connect` watched: nothing opened but files of `iris/fonts` and of the libraries' own folders; descriptions and tags in the text |
| `test_markup_of_the_library_is_text` | `<font size=40>x</font> &amp; <para>` and `a < b & c` come back as the Markdown means them |
| `test_characters_a_pdf_cannot_hold` (parametrized: `日`, `😀`, `ש`, `ا`; in a paragraph, a heading, code, a cell, an image description, an address) | `NotDrawable` with the character and `U+65E5`, `U+1F600`, …, and `docx` in the message; the DOCX holds them |
| `test_characters_that_cannot_be_seen` (both formats) | `a&#8238;b` and `a&shy;b`: `NotDrawable` with `U+202E`, `U+00AD` |
| `test_code_keeps_its_spaces` | indentation and `→` in a code block; a character only DejaVu Sans has is still drawn |
| `test_properties` | title `Riepilogo di marzo` from the first heading with text, also when it is not the first block; the given title without a heading; a heading of 300 characters gives a title of 255 in both; author, comments and `last_modified_by` empty; DOCX `created` is today, not 2013; language `it-IT` in both; `getpass.getuser()` and `socket.gethostname()` in no property |
| `test_pages` | A4 in both; numbered pages: the PDF text of page 2 holds `2`, the DOCX footer has a `PAGE` field; a table over two pages repeats its header; a row taller than a page is split |
| `test_a_layout_that_fails` | a writer patched to raise `RuntimeError("/home/x")`: `NotDrawable` without that path |
| `test_libraries_are_imported_when_used` | in a new process, `import iris.harness.typeset` leaves `reportlab`, `docx` and `markdown_it` out of `sys.modules` |
| `test_two_at_a_time` | eight PDFs drawn in four threads are all readable |

- [ ] **Step 2:** `.venv/bin/python -m pytest -q tests/test_typeset.py` → fails with `ModuleNotFoundError: iris.harness.typeset`.
- [ ] **Step 3:** Add dependencies, fonts, licence and package data; `.venv/bin/pip install -e '.[dev]'`.
- [ ] **Step 4: Write the reader**, shared by both writers. `MarkdownIt("commonmark", {"html": False, "maxNesting": 10_000}).enable("table").disable("reference")`: with the 20 of the preset what is deeper vanishes, while a real excess is a `RecursionError`, that becomes `NotDrawable`; without `reference` a definition stays as text. Cells beyond the header are recovered from the source line of the row (`token.map`) and joined to its last cell. Then one check of the characters drawn: `invisible` for both formats, the three rules of design decision 3 for the PDF; line feed and tab are not characters to draw.
- [ ] **Step 5: Write the PDF writer.** Suggested form: a flat list of paragraphs with `leftIndent` by level, capped, and the marker as `bulletText`: it splits over pages by itself, which nested `ListFlowable`s do badly. One function escapes text and is the only one that builds markup (decision 5). Tables with `repeatRows=1` and `splitInRow=1`. A module lock around the drawing: fonts are registered once for the process. An item that does not begin with a paragraph still gets its marker.
- [ ] **Step 6: Write the DOCX writer** by decisions 7 and 8, with the title cut at 255 in one place for both formats.
- [ ] **Step 7:** `.venv/bin/python -m pytest -q tests/test_typeset.py tests/test_web_package.py` → all pass; then the whole suite.
- [ ] **Step 8: Look at the pages.** Draw the fixture as a PDF, render each page with `pypdfium2` into `/home/pc/source/repos/iris/iris-orch/.worktrees/08-multimodal-b/pages/`, read the images, and correct what looks bad: overlaps, cut words, missing space, markers away from their text. Name the images in the report. No program here draws a DOCX: check its structure only, and say so.
- [ ] **Step 9:** Time both formats on 200,000 characters of ordinary Markdown (headings, paragraphs, lists) and report it; over 30 seconds is a finding.
- [ ] **Step 10: Commit** `iris-aex.25.2 08-multimodal-b: PDF and DOCX drawn from Markdown on this computer`.

---

### Task 3: [iris-aex.25.3] crea_documento in the three commands, Created documents with the effects

**Files:**
- Create: `iris/tools/documents.py`, `tests/test_documents.py`
- Modify: `iris/tools/__init__.py`, `iris/effects.py`, `iris/kept.py`, `iris/agent_hello.py`, `iris/chat.py`, `iris/live_conversation.py`, `iris/web/__main__.py`, `README.md`, `CLAUDE.md`
- Test: `tests/test_effects.py`, `tests/test_agent_hello.py`, `tests/test_chat.py`, `tests/test_web_command.py`, `tests/test_live_conversation.py`, `tests/test_read_document.py` (count of the Tools), and the budgets of tests set to the token

**Interfaces:**
- Consumes: Task 1 (`Workspace`, its errors, `check_free`, `create`, `folder`), Task 2 (`typeset`, `NotDrawable`).
- Produces:

```python
# iris/tools/documents.py
NAME = "crea_documento"; LONGEST = 200_000; SPEC: ToolSpec   # SIDE_EFFECT; required markdown, formato (enum pdf, docx), nome; additionalProperties False
def make(workspace: Workspace, on_created: Callable[[Path], None] | None = None) -> Callable[..., str]
# iris/tools/__init__.py: build_registry(..., reader=None, writer=None); registered right after read_document
# iris/effects.py
def print_effects(before, after, *, kept=False, documents: Sequence[Path] = ()) -> None
def print_documents(documents: Sequence[Path]) -> None        # nothing when empty
# iris/kept.py: print_kept_effects(kept, before, documents=())
# iris/live_conversation.py: LiveConversation(..., workspace: Workspace | None = None); .created() -> tuple[Path, ...]
```

- [ ] **Step 1: Write the failing tests** of the Tool in `tests/test_documents.py`, through `build_registry(...).execute(ToolCall(...))`:

| Test | Assertions |
|---|---|
| `test_both_formats` (AC10) | the scenario's Markdown; outcomes `riepilogo.pdf`, `riepilogo.docx`; text intact in both; `Heading 1` in the DOCX; `on_created` got the full path once for each |
| `test_the_owner_is_not_an_argument` | the properties are exactly `markdown`, `formato`, `nome`; `user_id` added → error `unknown field`; `registry.risk` is `SIDE_EFFECT` and `ApprovalGate.requires_approval` is false |
| `test_names` (parametrized) | for `pdf`: `riepilogo`→`riepilogo.pdf`, `v1.2`→`v1.2.pdf`, `relazioni/marzo.pdf` as it is, `Marzo.PDF` as it is, ` riepilogo `→`riepilogo.pdf` |
| `test_names_refused` (parametrized) | `riepilogo.docx`, `riepilogo.DOCX`, `.nascosto`, `.cartella/riepilogo`, `cartella/`, `.`, `a\nb`, `../../fuori.pdf`, `/tmp/x.pdf`, a link to outside: an error, the tree of `tmp_path` identical before and after, `on_created` never called |
| `test_the_same_name` (AC11) | second PDF named `riepilogo`: the error holds `riepilogo.pdf`; bytes identical; `typeset` not called again |
| `test_on_the_read_only_view` (AC9) | error, no folder made |
| `test_limits` | `"  "` straight to the function and through the registry; 200,001 characters: error that says 200,000; nothing made; exactly 200,000 is not refused for its length (with `typeset` patched) |
| `test_a_drawing_that_fails` | `typeset` patched to raise `NotDrawable("...")`: that error, no file |
| `test_a_character_the_pdf_cannot_hold` | `日`: the error names it with `U+65E5`; nothing made; the same as `docx` is made |
| `test_never_a_source` | documents and Workspace in their usual folders: after `ingest` of the documents folder no Segment comes from it; `read_document` with `riepilogo.pdf`, `lavoro/riepilogo.pdf` and the full path is an error |

- [ ] **Step 2:** Run them → fail with `ModuleNotFoundError: iris.tools.documents`.
- [ ] **Step 3: Write the Tool** in the order of design decision 9; its errors are `ToolError`. The description tells the model, in English: what it makes and where, which Markdown is drawn, that it does not replace a file (choose another name), that a PDF cannot hold emoji or scripts such as Japanese, Hebrew and Arabic while a DOCX can, and to give the path of the outcome in the answer.
- [ ] **Step 4: Write the failing tests of what is said:**
  - `tests/test_effects.py`: only effects; only documents (no `[no effects]`, no "simulated"); both (effects first); neither → `[no effects]`; the header is exactly `[documents created, real files on this computer]` and each path is on a line of its own through `one_line`.
  - `tests/test_agent_hello.py`: the scenarios *Document of a run* and *Document refused*; the document is listed when the next request of the Run fails, on `KeyboardInterrupt`, and when `Kept.snapshot` raises `DatabaseError` at the end; the first request offers ten Tools, `names[-5:] == ["read_archive", "read_document", "crea_documento", "remember", "update_profile"]`, and nobody is asked for an Approval.
  - `tests/test_chat.py`: `[document created: <full path>]` on standard error before the answer, and the list at the end.
  - `tests/test_live_conversation.py`: `created()` holds the document of a Conversation then replaced by `restart`, and is empty without a Workspace.
  - `tests/test_web_command.py`: the scenario *Document created from the page*, and the listing when `close` raises `DatabaseError`.
- [ ] **Step 5: Wire the commands.** `Workspace.for_user(settings.user, root=settings.files_path)`. `print_kept_effects` and `iris/web/__main__.py` call `print_documents` also when the effects are not known. `LiveConversation` keeps the list itself, under its lock: it outlives each Conversation. `tools_hello` does not change.
- [ ] **Step 6: Budgets.** For each test that fails only because the declaration is longer, raise the budget by the tokens of the declaration (`tools_tokens`), never by loosening an assertion; list them in the report. `tests/suite_before_framework.json` and the recorded outcomes of `tests/test_equivalence.py` are never rewritten.
- [ ] **Step 7: Docs.** `README.md`: a paragraph on Created documents after *Images and PDFs* (where they are, nothing replaced, what a PDF cannot hold, delete from the folder), `IRIS_FILES`, rows R8, R9, R10 / AC7–AC11 of the requirement map. `CLAUDE.md`: the three dependencies (ADR-0019) and who imports them; the course contracts; paths become files only through `Files` or `Workspace`; the Italian names.
- [ ] **Step 8:** The whole suite passes.
- [ ] **Step 9: Commit** `iris-aex.25.3 08-multimodal-b: crea_documento in the agent loop, its documents told with the effects`.

---

### Task 4: [iris-aex.25.4] Demos cartella and documenti

**Files:**
- Modify: `iris/demo_multimodale.py`, `README.md`, `CLAUDE.md` (the commands)
- Test: `tests/test_demo_multimodale.py`

**Interfaces:**
- Consumes: `Workspace` (Task 1), `documents.make` and `build_registry(..., writer=)` (Task 3), `Pdf` of `iris/harness/pdf.py` for the text of the PDF.
- Produces: `main(argv)` with one optional argument, `cartella` or `documenti`.

- [ ] **Step 1: Write the failing tests**, on the `out` fixture made to take the arguments:
  - `test_five_paths`: exit code 0; five lines `<path>: allowed` or `<path>: refused, <reason>`; only `riepilogo.pdf` allowed; the refused ones are `../fuori.pdf`, `/etc/passwd`, one in the folder of another Owner, and a link named `appunti.pdf`, that the demo makes itself.
  - `test_two_documents_and_a_refusal`: exit code 0; in order, the path and the text of the PDF, of the DOCX, then the error that names the taken name; the text holds `perché` and `€`.
  - `test_without_an_argument_it_does_what_it_did`: the output holds the Readings and none of the two demos; the existing tests stay as they are.
  - `test_the_files_of_the_owner_are_not_touched`: `IRIS_FILES` does not exist after both.
  - an unknown argument: exit code 2.
- [ ] **Step 2:** Run → fail (argparse refuses the argument, exit code 2).
- [ ] **Step 3: Implement** in a temporary folder. The calls go through the registry, so that the errors shown are those the model gets. The text of the DOCX is read with `zipfile` and `xml.etree`: only `typeset.py` imports `docx`.
- [ ] **Step 4:** `.venv/bin/python -m pytest -q tests/test_demo_multimodale.py` passes; run the three forms by hand and put their output in the report; then the whole suite.
- [ ] **Step 5: Commit** `iris-aex.25.4 08-multimodal-b: demos of the workspace and of the documents`.

---

### Task 5: [iris-aex.25.5] File in the page: view, download, Created documents under an answer

**Files:**
- Modify: `iris/web/server.py`, `iris/web/view.py`, `iris/web/texts.py`, `iris/web/static/index.html`, `app.js`, `style.css`, `iris/web/__main__.py`, `iris/demo_pagina.py`, `README.md`, `CLAUDE.md`
- Create: `tests/test_web_files.py`
- Test: `tests/test_web_view.py`, `tests/test_web_static.py`, `tests/test_web_server.py`, `tests/test_demo_pagina.py`
- Browser scripts: `/home/pc/source/repos/iris/iris-orch/.worktrees/08-multimodal-b/qa-ui/` (git-ignored; copy `lib.mjs` and `node_modules` from `.worktrees/08-multimodal-a/qa-ui/` and change `APP` and `SHOTS`)

**Interfaces:**
- Consumes: `Workspace.files`, `.resolve`, `.folder`, `WorkspaceError` (Task 1); `LiveConversation(workspace=)`, `documents.SPEC`, `documents.NAME` (Task 3).
- Produces:

```python
# iris/web/server.py
def create_app(live, port, files=None, workspace: Workspace | None = None) -> FastAPI
def serve(live, listener, port, files=None, workspace: Workspace | None = None) -> None
# iris/web/view.py: pure, no disk
def page(state, known=None, *, folder: Path | None = None, listing: Listing | None = None,
         there: Callable[[str], bool] = lambda path: False, now: datetime | None = None) -> dict
# listing None with a folder: it could not be read
```

```json
"files": {"folder": "/…/lavoro", "list": [{"name": "…", "path": "…", "text": "PDF, 24 KB, oggi alle 10:32"}], "more": false, "problem": null}
"exchanges": [{"documents": [{"name": "riepilogo.pdf", "path": "riepilogo.pdf", "there": true}]}]
```

`name` is `visible_only(path)`, `path` is the raw one, for the address only.

- [ ] **Step 1: Write the failing tests of view and texts:**
  - `texts.file_text(path, size, modified, now)`: `PDF, 24 KB, oggi alle 10:32`; `DOCX, 38 KB, ieri alle 18:05`; before yesterday `date_text`; without an extension `File`; sizes `512 byte`, `24 KB`, `1,2 MB` (thousands, as `LARGEST`).
  - `documents` of an exchange: from the outcomes that succeeded, of ended Turns and of the one in progress, once for each path; also of a request that failed later; a failed call gives none.
  - step: `Ha creato il documento riepilogo.pdf`; failed: `Documento non creato` with the error as detail.
  - `files` empty, listed, more than 200, unreadable (`problem` = `Non riesco a leggere la cartella dei file.`), and without a Workspace (`folder` null).
- [ ] **Step 2: Write the failing tests of the server** in `tests/test_web_files.py`:
  - *Files listed*, *More than 200*, *No files yet* (no folder made), a name that is not UTF-8 beside a good one (200, the good one listed), an unreadable Workspace (200, the Conversation is there).
  - *Downloaded*: `relazioni/perché €.pdf` → same bytes, `application/octet-stream`, `Content-Disposition` `attachment` with `filename*=utf-8''perch%C3%A9%20%E2%82%AC.pdf`, every header of `_SECURITY_HEADERS`; also names with `%`, `#`, `?` and `+`.
  - Not found, all with one identical body `{"error": "not_there"}`: `..%2Fallegati%2Ffoto.png`, `%2e%2e/allegati/foto.png`, `%2Fetc%2Fpasswd`, a link to outside, `.nascosto`, `.cartella/x.pdf`, a folder, a missing file, an empty path, and any path without a Workspace.
  - Host `evil.example:8700` → 403; `Cross-Origin-Resource-Policy: same-origin` on every kind of answer (page, asset, API, 403, 404).
  - *Deleted since*: a saved Conversation opened again after the file was deleted gives `there: false`.
- [ ] **Step 3:** Run → fail. **Step 4: Implement** server, view and texts by design decisions 11 and 12. The route raises `LookupError("no file")`, that the handler already answers; the name of the download is that of the path asked, not of where a link leads.
- [ ] **Step 5: The page.** Update `tests/test_web_static.py` first: 8 entries off, `file` after `conoscenza` among the views, the words of the view. Then:
  - `index.html`: the entry `<a class="entry" href="#file" data-entry="file">` with its icon; the view with the texts of the sketch in `design.md`, the folder in a `<code>`; the notice of the 200; a template for a file and one for a Created document; `<ul class="documents">` between `.answer` and `.sources`.
  - `Scarica` is `<a class="download" download>` with the name in a `.sr` span; its address is `/api/files/` and each part of the path through `encodeURIComponent`. The attribute `download` stays without a value: with it a file deleted meanwhile is a failed download, without it the browser would leave the page.
  - `app.js`: `drawFiles` and the documents of an exchange touch only what changed, as `drawPile` and `drawSources` do: the link keeps its focus while the page updates.
  - `style.css`: colours only from the variables; `Scarica` at least 40 px high; long names break; both themes.
- [ ] **Step 6: The demo.** `DOCUMENT_REQUEST = "Preparami un riepilogo in PDF"`: calls `crea_documento` for `riepilogo`, then answers `Ho preparato il riepilogo: riepilogo.pdf`, or, when the outcome is an error, that the document was not created because a file with that name is already there. The Workspace is in the temporary folder of the files; `demo_live` adds `documents.SPEC` to the budget when it has a `workspace`; the request is among those printed, in the docstring and in `README.md`. Tests: both answers, and the tests of the budget as they are.
- [ ] **Step 7:** The whole suite passes.
- [ ] **Step 8: In the browser**, at 1440 and 390 px, both themes, with scripts `f1-files.mjs` and `f2-documents.mjs` on `iris.demo_pagina`: empty view; the document appears in the open view while the Run goes on; the download saved by the browser is identical to the file; a deleted file is said to be no longer there, without a reload; the focus stays on `Scarica` through an update; reload and Back on `#file`; no sideways scroll with a name of 100 characters; no console problem; nothing outside localhost. Look at the screenshots and name them in the report.
- [ ] **Step 9: Commit** `iris-aex.25.5 08-multimodal-b: the files of the workspace in the page, with their download`.
