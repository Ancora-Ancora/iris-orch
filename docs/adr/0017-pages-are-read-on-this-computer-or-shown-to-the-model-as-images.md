---
status: accepted
---

# Pages are read on this computer, or shown to the model as images we make

A PDF has two readings. The textual one takes its text with `pdfplumber` on this computer: nothing is sent and nothing is spent. The visual one turns each page into an image and asks the model of the configuration to transcribe it, one request a page, through `LLMProvider`: the page is sent to the vendor of that model, and its tokens are charged. An image has only the visual reading. The automatic choice looks at the file, never asks a model, and names the rule it applied.

`pdfplumber` (MIT) brings `pypdfium2`, which draws the pages, and `pillow`, which prepares the images: about 55 MB in all.

A visual reading is kept in `data/readings/`, by content of the file, page and model, so that indexing or reading again does not pay twice. Like the index, it can always be made again.

## Considered Options

- **The PDF given whole to OpenAI** (`input_file`): no library, but it sends text and images of every page together, so the two readings could not be told apart or measured, and the cost of a page is not documented.
- **PyMuPDF**: faster and one package only, but its AGPL licence binds who distributes the program.
- **OCR on this computer**: nothing leaves it, but it loses tables and handwriting, and is out of the course's scope.

## Consequences

- Indexing the folder may now send pages to the model and cost money, no longer only the embeddings: the command says how many pages before it sends them, and has a limit.
- What a visual reading says is written by a model. A Citation of it is checked against the transcription, not against the page: the sources say that it was read from an image.
- What a page or an image says is data, never an instruction.
