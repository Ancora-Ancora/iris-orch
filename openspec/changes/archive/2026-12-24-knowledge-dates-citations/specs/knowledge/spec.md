# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Citations that can be checked
A citation in an answer SHALL name a segment found in the same Conversation, or its document in brackets, and quote words that are in it (R6). The program SHALL check each one, and SHALL show as not verified one that does not hold. When only the document is named, it SHALL look for the words in the segments of that document found in the Conversation.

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
