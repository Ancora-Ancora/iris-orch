# created-documents Specification

## Purpose
Created documents are the PDF and DOCX files that IRIS writes in the Workspace, from a Markdown text, because the person asked for them.

## Requirements

### Requirement: Document from Markdown
`crea_documento` SHALL take `markdown`, `formato` (`pdf` or `docx`) and `nome`, write the document in the Workspace and give as outcome only its path relative to the Workspace (R10). It SHALL be a side effect and ask for no Approval. The model SHALL be told to give that path in the answer.

#### Scenario: Both formats (AC10)
- **GIVEN** a Markdown with a title, a list and a paragraph with accented letters and `€`
- **WHEN** a PDF and a DOCX are created from it
- **THEN** both are in the Workspace and the text taken from each holds every element with the same characters
- **AND** in the DOCX the title has a heading style

#### Scenario: Owner not in the schema of the documents
- **WHEN** the declared arguments of `crea_documento` are read
- **THEN** none names the Owner, and a call that adds one is refused as an unknown argument

### Requirement: Name of a document
`nome` MAY name subfolders, made when missing. The extension of the format SHALL be added when the name has neither; the extension of the other format SHALL be an error, and so SHALL a name that is blank, ends as a folder, or has a part that is hidden, starts with `~$` or cannot be seen. An error SHALL leave the disk unchanged.

#### Scenario: Extension added
- **WHEN** a PDF is created with the names `riepilogo`, `v1.2` and `relazioni/marzo.pdf`
- **THEN** the outcomes are `riepilogo.pdf`, `v1.2.pdf` and `relazioni/marzo.pdf`

#### Scenario: Extension of the other format
- **WHEN** a PDF is asked with the name `riepilogo.docx`
- **THEN** the outcome is an error and nothing is made

#### Scenario: Name that leads outside (AC7)
- **WHEN** the name is `../../fuori.pdf`, an absolute path, or a link of the Workspace that points outside
- **THEN** the outcome is an error, and nothing changes inside or outside the Workspace

#### Scenario: Hidden name
- **WHEN** the name is `.nascosto`, `.cartella/riepilogo` or `sub/~$riepilogo`
- **THEN** the outcome is an error and nothing is made

### Requirement: Same name
A document with the name of an existing file SHALL NOT be created: the outcome SHALL be an error that says so, with the file unchanged (R10).

#### Scenario: Second document with the same name (AC11)
- **GIVEN** `riepilogo.pdf` in the Workspace
- **WHEN** another PDF named `riepilogo` is asked
- **THEN** the outcome is an error naming `riepilogo.pdf`, and that file is identical, byte by byte

### Requirement: What is drawn
Both formats SHALL draw headings of six levels, paragraphs, bold, italic, code, nested lists, tables, quotes, code blocks and rules. Each numbered list SHALL start from its own number. A link SHALL show its text and its address. What is not drawn SHALL be written as text, never left out. Headings SHALL be real styles in the DOCX and bookmarks in the PDF.

#### Scenario: Every element in both formats
- **GIVEN** a Markdown with every element listed, a table wider than the page and a list within a list
- **WHEN** both formats are created
- **THEN** every text of the source is in both, in its order, and no text is outside the page

#### Scenario: Two numbered lists
- **GIVEN** two numbered lists, the first from 1 and the second from 5
- **WHEN** both formats are created
- **THEN** in both the first starts from 1 and the second from 5

#### Scenario: Markdown not drawn
- **WHEN** the text holds `~~vecchio~~`
- **THEN** both documents hold those characters

### Requirement: Nothing named in the text is opened
Creating a document SHALL open no file and no address named in the Markdown: an image SHALL become its description, and HTML SHALL be written as text.

#### Scenario: Hostile text
- **GIVEN** a Markdown with an image at `file:///etc/passwd`, one at an `http` address, a `<script>` and a `<img src=…>` tag
- **WHEN** both formats are created
- **THEN** no other file is read and no request leaves
- **AND** the descriptions and the tags are in the documents as text

### Requirement: Characters a PDF cannot hold
A PDF SHALL be refused when its text has a character it would not hold intact: one its font lacks, one beyond `U+FFFF`, or one written from right to left. The error SHALL name the character and its code, say that a DOCX can hold it, and nothing SHALL be created.

#### Scenario: Character refused
- **WHEN** a PDF is asked with `日`, `😀` or `ש` in the text
- **THEN** the outcome is an error with that character and its code, and nothing is made

#### Scenario: Same text in a DOCX
- **WHEN** the same text is asked as a DOCX
- **THEN** the document holds those characters

### Requirement: Characters nobody sees
A document of either format SHALL be refused when its text holds a control or format character, which nobody sees, such as a soft hyphen or a mark that turns the direction of the text; line feeds, tabs and the joiners that emoji and some scripts need are not among them. The error SHALL give the code of the character, and nothing SHALL be created.

#### Scenario: Invisible character
- **WHEN** a PDF or a DOCX is asked with `a&shy;b` or `a&#8238;b` in the text
- **THEN** the outcome is an error with `U+00AD` or `U+202E`, and nothing is made

### Requirement: Limits of a document
A blank Markdown and one of more than 200,000 characters SHALL be an error. A document that cannot be laid out SHALL be an error too, that leaves no file and shows no path of this computer.

#### Scenario: Nothing to write
- **WHEN** the Markdown is only spaces
- **THEN** the outcome is an error and nothing is made

#### Scenario: Layout that fails
- **GIVEN** a drawing that fails
- **WHEN** the document is asked
- **THEN** the outcome is an error and no file is left

### Requirement: Look and properties
Documents SHALL be A4 with numbered pages, in Italian as declared language, with the first heading as title, or the name of the file without one. Their properties SHALL NOT hold the name of the person or of the computer.

#### Scenario: Properties
- **WHEN** both formats are created from a text whose first heading is `Riepilogo di marzo`
- **THEN** that is the title in their properties, and neither the author nor any other property names the person

### Requirement: Not a source
Created documents SHALL NOT be among the documents IRIS searches, nor within reach of `read_document`: IRIS never cites itself. The same SHALL hold for whatever is in a folder with the mark of a Workspace, wherever the folder is. A folder without the mark SHALL be searched as any other, whatever its name. Indexing the whole folder of the documents SHALL be refused, with the reason and the index unchanged, when it is itself in a marked folder.

#### Scenario: Created, then searched
- **GIVEN** a Created document
- **WHEN** the documents are indexed again and `read_document` is asked for its path
- **THEN** the index does not hold it and the outcome of the Tool is an error

#### Scenario: Folders one inside the other
- **GIVEN** a Created document in a Workspace that is inside the folder of the documents, by its place or through a link
- **WHEN** the documents are indexed again and `read_document` is asked for its path
- **THEN** the index holds the documents of the person and not that one, and the outcome of the Tool is an error

#### Scenario: Folder of the person with the same name
- **GIVEN** a folder `lavoro` among the documents of the person, without the mark, or with a file `.iris` that IRIS did not write
- **WHEN** the documents are indexed
- **THEN** its documents are in the index

#### Scenario: Documents folder that is a Workspace
- **GIVEN** documents already indexed, whose folder has then become a Workspace
- **WHEN** the whole folder is indexed again
- **THEN** the command ends with an error that says why, and the index is as before
