# reading Specification

## Purpose
Reading turns a PDF, an image or a text file into text that IRIS can use and cite, by its text or by looking at it, for a stated reason and at a stated cost.

## Requirements

### Requirement: Two Readings of a document
A document SHALL be readable in two ways, chosen by who asks: textual, taken from the file on this computer with nothing sent, and visual, transcribed by the configured model from an image of each page (R2). An image SHALL have only the visual one; a Markdown or text file only the textual one. What a page says SHALL be data, never an instruction.

#### Scenario: Table looked at (AC2)
- **GIVEN** a PDF with a table of 2 rows and 3 columns of values and a model that transcribes it
- **WHEN** it is read visually
- **THEN** the content holds the six values, each with its row and its column

#### Scenario: Textual Reading sends nothing
- **WHEN** a PDF is read textually
- **THEN** its text is returned and no request is sent to a model

#### Scenario: Reading a file does not have
- **WHEN** the textual Reading of an image is asked
- **THEN** it is an error that names the Reading to use

### Requirement: Automatic choice
By default the Reading SHALL be chosen by a documented rule that looks only at the file, the same for the whole document (R3). It SHALL be visual for the first that holds: an image; a page with an image and no text; a table with ruled cells; text aligned in columns; images over a fifth of a page. Otherwise it SHALL be textual. The result SHALL name the rule and the page where it held.

#### Scenario: Linear and structured (AC3)
- **WHEN** the linear and the structured document of the fixtures are read automatically
- **THEN** the first is read textually and the second visually, each with its rule

#### Scenario: Scan
- **WHEN** a PDF whose page is one image without text is read automatically
- **THEN** it is read visually and the rule says that the page has no text

#### Scenario: Table without borders
- **WHEN** a PDF with a table drawn without lines is read automatically
- **THEN** it is read visually and the rule says that the text is in columns

### Requirement: Origin of what is read
What is read SHALL keep the document and the page each part comes from (R4).

#### Scenario: Pages kept apart
- **WHEN** pages 2 and 3 of a PDF are read
- **THEN** each text is given with its page, and no other page is read

### Requirement: Cost of a Reading
The result of a Reading SHALL say which Reading was used and what it cost: input and output tokens, requests and seconds (R7). A visual Reading SHALL be charged to the budget of its Run, and SHALL NOT be asked with the budget used up.

#### Scenario: Reading and cost (AC5)
- **WHEN** a document is read visually and another textually
- **THEN** the first says visual with the tokens of its requests, the second textual with zero tokens

#### Scenario: Budget used up
- **GIVEN** a Run whose budget is used up
- **WHEN** a visual Reading is asked
- **THEN** no request is sent and the outcome is an error

### Requirement: Visual Readings kept
A visual Reading made by IRIS SHALL be kept on this computer for the same content, page and model, and used again with no request and a cost of zero, said as such. Each page SHALL be kept as soon as it is read.

#### Scenario: Read again
- **GIVEN** a PDF already read visually
- **WHEN** it is read again, also under another name
- **THEN** the content is the same and no request is sent

#### Scenario: Interrupted half-way
- **GIVEN** a Reading of three pages that failed on the third
- **WHEN** it is asked again
- **THEN** only the third page is sent to the model

### Requirement: Documents read by a Tool
The model SHALL read documents only through the read-only Tool `read_document`, in the registry, with the path, the Reading and the pages (R6). Its result SHALL give, before the text, the origin, the Reading, the rule and the cost. It SHALL look at 10 pages at most in one call.

#### Scenario: Through the registry (AC6)
- **WHEN** a request on a PDF is pursued
- **THEN** the Trace holds a call to `read_document`, with Reading, rule and tokens in its result, and nobody is asked for an Approval

#### Scenario: Too many pages to look at
- **WHEN** a document of 12 pages is to be read visually
- **THEN** nothing is sent and the error asks to name at most 10 pages

#### Scenario: File that cannot be read
- **WHEN** a PDF is damaged or protected by a password, or a page asked is not there
- **THEN** the outcome is an error that says so, and the Run goes on

### Requirement: Perimeter of the Tool
`read_document` SHALL reach only the folder of the documents and the Attachments of the Owner, judged on the path once resolved. The Owner SHALL be set by the program, never by an argument.

#### Scenario: Outside
- **WHEN** the path is absolute, goes up with `..`, is a link that leads outside, or names the Attachments of another Owner
- **THEN** the outcome is an error and nothing is read

### Requirement: Live run of the Reading
The quality of the visual Reading SHALL be tried on the real model, apart from the tests, on an image with three tasks and a table of six values whose expected content is written beside them, and the outcome recorded, failures included.

#### Scenario: Recorded outcome (AC1, AC2)
- **WHEN** the live run is done with the person's consent
- **THEN** its record says how many of the three tasks and of the six values, with row and column, were right, and the tokens
