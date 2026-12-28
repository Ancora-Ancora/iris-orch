# knowledge Specification

## Purpose
Knowledge lets IRIS answer from the person's own documents: they are indexed from one folder, searched by meaning, and cited in a form the program checks, with their dates.

## Requirements

### Requirement: Ingestion of documents
`ingest(paths)` SHALL segment and index Markdown, text, PDF and image files by a configurable `ChunkPolicy` and report files and segments indexed and an error for each path that failed (R4). A failed file SHALL NOT count. One that cannot be read as a document SHALL leave no segments; one whose embeddings cannot be had SHALL keep those it had. A file indexed again SHALL replace its earlier segments.

#### Scenario: Missing path (AC7)
- **WHEN** a path that does not exist is given with a good one
- **THEN** it is in the errors, and the counts are those of the good one

#### Scenario: No paths
- **WHEN** no path is given
- **THEN** the counts are zero and there is no error

#### Scenario: Indexed again
- **GIVEN** a file already indexed and then shortened
- **WHEN** it is indexed again
- **THEN** none of its earlier segments is found

#### Scenario: No longer a document that can be read
- **GIVEN** a file already indexed, whose date is then made not valid
- **WHEN** it is indexed again
- **THEN** it is in the errors and none of its segments is found

#### Scenario: Embeddings that cannot be had
- **GIVEN** a file already indexed and then changed
- **WHEN** it is indexed again and its embeddings cannot be had
- **THEN** it is in the errors, and a search still finds its earlier segments

### Requirement: Index in use while it changes
A program that searches SHALL find what another program indexed meanwhile, without being started again. Reading SHALL NOT change the index. An index made anew SHALL take the place of the one there only when finished; if no document could be indexed, the earlier one SHALL stay.

#### Scenario: Indexed by another program
- **GIVEN** an open program that has already searched
- **WHEN** another one indexes changed documents
- **THEN** the next search finds the new texts by their own meaning

#### Scenario: New model whose service is down
- **GIVEN** an index of one model
- **WHEN** it is made anew with another and no embedding can be had
- **THEN** the command ends with an error and the earlier index is still there

#### Scenario: Path outside the folder
- **WHEN** a path outside the folder of the documents is given
- **THEN** it is an error and no indexed document changes

### Requirement: Relevant segments
`Retriever.search` SHALL return at most `k` segments, the most similar first, with their cosine similarity, and none below the threshold (R5, R8). Measures of retrieval SHALL be said to count the document of origin, not the passage.

#### Scenario: At most k (AC4)
- **WHEN** more segments than `k` are above the threshold
- **THEN** `k` are returned, in order of score

#### Scenario: Below the threshold (AC9)
- **GIVEN** an index with one segment, less similar than the threshold
- **WHEN** it is searched
- **THEN** nothing is returned and the Tool says that nothing was found

#### Scenario: Right document without the answer (AC19)
- **GIVEN** a segment of the expected document that does not hold the answer
- **WHEN** recall is measured
- **THEN** it counts, and the measure is named as one of documents

### Requirement: One embedding model for an index
An index SHALL record the model that built it. Opened with another model it SHALL raise `EmbeddingMismatch`, asking to index again, unless it is empty (R8).

#### Scenario: Another model (AC8)
- **GIVEN** an index with segments built by one model
- **WHEN** it is opened with another
- **THEN** `EmbeddingMismatch` is raised and no result is given

### Requirement: Dates of documents
Each segment SHALL carry the `date` its document declares in its header, or in its name when it is a PDF or an image, or none; the date of the file SHALL NOT stand in for it. A date that is not valid is an error of the file (R11). With `after`, only segments with that date or later SHALL be returned (R12).

#### Scenario: Declared, missing, wrong (AC14)
- **GIVEN** three documents: dated `2025-03-10`, without header, with a date that is not valid
- **WHEN** they are indexed
- **THEN** the first has segments with that date, the second without, the third is an error

#### Scenario: Limit on the date (AC15)
- **WHEN** a search has `after`
- **THEN** no earlier and no undated segment is returned

### Requirement: Search as a Tool
Documents SHALL be reached by the model only through the read-only Tool `search_docs`, in the registry (R7). It SHALL give identifier, origin and date, or `data non indicata`, before each text. The model SHALL NOT choose the index. Text of a document SHALL be data, never an instruction.

#### Scenario: Through the registry (AC5)
- **WHEN** a question on the documents is pursued
- **THEN** the Trace holds a call to `search_docs`, and no other part of the loop reaches the index

#### Scenario: Service of the embeddings down
- **WHEN** the embeddings cannot be had during a search
- **THEN** the call fails with a message, and the Run goes on

### Requirement: Citations that can be checked
A citation in an answer SHALL name a segment found or a page read in the same Conversation, or its document in brackets, and quote words that are in it (R6). The program SHALL check each one, and SHALL show as not verified one that does not hold. When only the document is named, it SHALL look for the words in what the Conversation found or read of it.

#### Scenario: Citation that holds (AC3)
- **WHEN** the answer quotes words of a segment found and names it
- **THEN** the citation gives the origin of the segment

#### Scenario: Citation made up
- **WHEN** the answer names a segment never found, or words that are not in it
- **THEN** it is shown as not verified, with no origin

#### Scenario: Nothing found (AC6)
- **GIVEN** a question on something not in the documents
- **WHEN** the search finds nothing
- **THEN** the Tool tells the model to say so, and the answer has no citation

#### Scenario: Only the document is named
- **GIVEN** two segments of `a.md` found in the Conversation
- **WHEN** the answer has `«words» [a.md]` with words of the second
- **THEN** the citation holds and names the second segment

#### Scenario: Only the document is named, and it does not hold
- **WHEN** the answer has `«words» [a.md]` and the words are in no segment of `a.md` found, or `a.md` was never found
- **THEN** it is shown as not verified, with no origin

#### Scenario: Document mentioned
- **WHEN** the answer has `[a.md]` with no quoted words before it, or a link `[a.md](https://...)`
- **THEN** nothing is shown as not verified

#### Scenario: Page read by the Tool
- **GIVEN** page 2 of `scheda.pdf` read with `read_document`
- **WHEN** the answer has `«words» [scheda.pdf#p2]` with words of that page
- **THEN** the citation holds and gives the document and page 2

### Requirement: Versions in conflict
When segments of different dates give different values for the same fact, IRIS SHALL be told to answer with the latest, to cite it, and to give an earlier value only with its date and as superseded (R13).

#### Scenario: Instruction with the results
- **WHEN** the segments found have different dates
- **THEN** the result of the Tool says which rule to follow

### Requirement: How a date is declared
In the header of a document `date` and `data` SHALL be the same name, whatever the case. The date SHALL be in the form `YYYY-MM-DD`: any other value, two different dates, or a date in a shape that is not `name: value` SHALL be an error of the file that shows the right form. A date under any other name SHALL be ignored. Text between two rules that is not a header SHALL stay text of the document.

#### Scenario: Italian name
- **GIVEN** a document whose header has `Data: 2025-03-10`
- **WHEN** it is indexed
- **THEN** its segments have that date, and the header is not in their text

#### Scenario: Other form of the value
- **WHEN** a document with `data: 10/03/2025` or `data: 10 marzo 2025` in its header is indexed
- **THEN** it is in the errors, with the right form, and none of its segments is found

#### Scenario: Both names
- **GIVEN** a document with the same date under `date` and `data`, and one with two different dates
- **WHEN** they are indexed
- **THEN** the first has segments with that date, and the second is an error

#### Scenario: Other shape
- **WHEN** a document whose header has `date = 2025-03-10` or `**Data:** 2025-03-10` is indexed
- **THEN** it is in the errors, with the right form

#### Scenario: Other name
- **WHEN** a document whose header has a title and `data di pubblicazione: 2025-03-10` is indexed
- **THEN** it has segments without a date, and there is no error

#### Scenario: Text between two rules
- **WHEN** a document that begins with a sentence and `**Data:** 2025-03-10` between two rules is indexed
- **THEN** there is no error, and both are in its text

### Requirement: PDFs and images among the documents
A PDF or an image of the folder SHALL be read with the automatic choice and go in the same index as the other documents, found and cited in the same way (R5). A segment SHALL NOT cross from one page to the next and SHALL carry its page. One whose Reading fails SHALL be an error of the file and keep the segments it had. A file not changed SHALL NOT be read again.

#### Scenario: PDF found and cited (AC4)
- **GIVEN** a PDF of two pages indexed with a Markdown document
- **WHEN** a question on its second page is searched and answered with a citation
- **THEN** the segment is found with page 2, and the citation holds with document and page

#### Scenario: Model that cannot be reached
- **GIVEN** a scan already indexed and then changed
- **WHEN** it is indexed again and the model cannot be reached
- **THEN** it is in the errors, and a search still finds its earlier segments

#### Scenario: Nothing changed
- **WHEN** a folder already indexed is indexed again
- **THEN** no page is sent to the model

### Requirement: Date in the name of a file
The date of a PDF or an image SHALL be the one written as `YYYY-MM-DD` in its name; with none, one that is not a day, or two that differ, it SHALL have no date.

#### Scenario: Name with a date
- **WHEN** `verbale-2023-11-28.pdf` and `scheda.pdf` are indexed
- **THEN** the segments of the first have the date 28 November 2023, those of the second none

### Requirement: Read from an image
A segment or a page that comes from a visual Reading SHALL be told as such with each citation of it: the words are checked against the transcription, not against the page.

#### Scenario: Citation of a scan
- **WHEN** an answer cites a segment of a scan
- **THEN** its source says the page and that it was read from an image

### Requirement: Citation that supports a value
Whether a Citation supports a value of a table SHALL be decided by the program, without a model (R12). It does only when it is of the document of the cell and its text holds the value on the same line as the heading of its row, and the heading of its column on any line. They SHALL be compared as whole words and whole numbers; case, spaces and marks of emphasis SHALL NOT count.

#### Scenario: Row, column and value (AC13)
- **GIVEN** the cell `115 km` of row `Tour` and column `VB-10 X` in `scheda.pdf`
- **WHEN** a Citation of `scheda.pdf` has the line of the headings and `| Tour | 95 km | 115 km |`
- **THEN** it supports the value

#### Scenario: Value of another row (AC13)
- **WHEN** a Citation of the right document has the value only on the line of another row
- **THEN** it does not support it, also when the heading of the right row is on another line

#### Scenario: Value without its row (AC13)
- **WHEN** a Citation of the right document has the value and the heading of the column, but not the heading of the row
- **THEN** it does not support it

#### Scenario: Value without its column
- **WHEN** a Citation of the right document has the row and the value, but not the heading of the column
- **THEN** it does not support it

#### Scenario: Another document (AC13)
- **WHEN** a Citation of another document has the same row, column and value
- **THEN** it does not support it

#### Scenario: Part of a number
- **GIVEN** a cell with the value `150`
- **WHEN** the line of its row has `1.150`
- **THEN** the Citation does not support it

#### Scenario: Written with emphasis or in another case
- **WHEN** the row is written `| **TOUR** | 95 km |  115   km |`
- **THEN** it supports the value as if it were written plainly

### Requirement: Extract of a citation
A Citation that holds SHALL give its extract: the words quoted, on the lines they have in the Segment, preceded by the headings of their table when they begin in a row of it. The headings SHALL come only from the same Segment, and the extract SHALL NOT be widened to the rest of a row. The words quoted, and what makes a Citation hold, SHALL NOT change.

#### Scenario: Row quoted without the headings
- **GIVEN** a Segment with a table
- **WHEN** the answer quotes its third row whole
- **THEN** the extract has the headings of the table and that row, each on its line

#### Scenario: Headings already quoted
- **WHEN** the words quoted begin with the line of the headings
- **THEN** the extract is the words quoted, and no headings are added

#### Scenario: Only the value quoted (AC13)
- **WHEN** the answer quotes only `115 km` from a row
- **THEN** the Citation holds, its extract has no heading of the row, and it does not support the value

#### Scenario: Headings lost by the chunking
- **GIVEN** a Segment that begins in the middle of a table, without its headings
- **WHEN** a row of it is quoted
- **THEN** the extract has no headings

#### Scenario: Words outside a table
- **WHEN** the words quoted begin in a sentence
- **THEN** the extract is the words quoted

### Requirement: Whole rows quoted
`search_docs` and `read_document` SHALL tell the model to copy, for a value of a table, the whole row as it is written, bars included.

#### Scenario: Told with the Tools
- **WHEN** the Tools are offered to the model
- **THEN** the description of each of the two says so

### Requirement: Tables cut between rows
A chunking `table` SHALL be available beside `recursive` and `fixed`. It SHALL cut a Markdown table only between rows, and each passage that goes on with one SHALL begin with its two heading lines. There SHALL be no overlap inside a table, and no passage SHALL be longer than the size. Text outside tables SHALL be cut as by `recursive`.

#### Scenario: Table longer than a passage
- **GIVEN** a table of 40 rows, longer than three passages
- **WHEN** it is cut by `table`
- **THEN** every row is whole in exactly one passage, and each passage has the headings of the table once

#### Scenario: Row longer than a passage
- **WHEN** a row is longer than the size
- **THEN** that row is cut as text, no passage is longer than the size, and the other rows stay whole

#### Scenario: Headings that do not fit
- **WHEN** a row fits in the size, but not together with the headings
- **THEN** the row is whole in a passage without them

#### Scenario: No table
- **WHEN** a text without tables is cut by `table` and by `recursive`
- **THEN** the passages are the same

#### Scenario: Markdown document
- **WHEN** a Markdown document with a long table is indexed with `table`
- **THEN** its rows are found with their headings, as those of a PDF

### Requirement: One chunking chosen by measure
The indexing command and every other indexing of IRIS SHALL use one chunking, the one the comparison chose (R11). When it changes, the next indexing SHALL index every document again without being asked, and SHALL NOT send again a page already read. An index made before SHALL go on working until then.

#### Scenario: Index of before
- **GIVEN** an index made with another chunking
- **WHEN** a question is searched
- **THEN** its Segments are found and cited as before

#### Scenario: Next indexing
- **GIVEN** a folder with a scan, indexed with another chunking
- **WHEN** the command runs with no other argument
- **THEN** every document is cut again and no page is sent to the model
