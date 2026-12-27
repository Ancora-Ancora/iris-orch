---
status: accepted
---

# Created documents are drawn from Markdown on this computer, with ReportLab and python-docx

IRIS writes a PDF or a DOCX from a Markdown text given by the model. `markdown-it-py` (MIT, already installed through Chroma) reads the Markdown once, and the two formats are drawn from what it read: the PDF by `reportlab` (BSD), the DOCX by `python-docx` (MIT, with `lxml`). Nothing is sent anywhere, no other program is needed, and about 25 MB are added.

The PDF uses DejaVu Sans, whose files travel with the package: the fonts every PDF reader has hold only the characters of Western Europe, and those of the system differ from one computer to another. A character the PDF cannot hold makes it fail with an error that names it, since ReportLab would write something else in silence: one the font does not have, such as Japanese; one beyond U+FFFF, such as an emoji, even when the font has it; one written from right to left, such as Hebrew, which would come out reversed. The DOCX has no such limit.

## Considered Options

- **`fpdf2`** for the PDF: tried, it writes accents, `€` and tables as well, but its licence is LGPL and it brings `fonttools`, 35 MB more.
- **HTML to PDF (WeasyPrint, a browser)**: better looking, but it needs libraries of the system, and an HTML engine opens files and addresses named in the text.
- **Pandoc or LibreOffice**: every format at once, but a program to install apart.
- **A Markdown reader of our own**: no dependency, but nested lists and tables are where it would go wrong.

## Consequences

- The text comes from a model, that may have read hostile content. Nothing it names is ever opened: an image becomes its description, HTML stays text, and what ReportLab would take as markup is escaped.
- What the reader does not draw is written as text, never left out.
