# Spec Delta

## ADDED Requirements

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
