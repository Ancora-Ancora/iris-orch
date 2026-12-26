# Spec Delta

## MODIFIED Requirements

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

### Requirement: Dates of documents
Each segment SHALL carry the `date` its document declares in its header, or in its name when it is a PDF or an image, or none; the date of the file SHALL NOT stand in for it. A date that is not valid is an error of the file (R11). With `after`, only segments with that date or later SHALL be returned (R12).

#### Scenario: Declared, missing, wrong (AC14)
- **GIVEN** three documents: dated `2025-03-10`, without header, with a date that is not valid
- **WHEN** they are indexed
- **THEN** the first has segments with that date, the second without, the third is an error

#### Scenario: Limit on the date (AC15)
- **WHEN** a search has `after`
- **THEN** no earlier and no undated segment is returned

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

## ADDED Requirements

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
