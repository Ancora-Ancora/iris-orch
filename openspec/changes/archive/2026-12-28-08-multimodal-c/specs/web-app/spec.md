# Spec Delta

## ADDED Requirements

### Requirement: Headings of a table under a source
Under the words quoted by a source the page SHALL show the headings of their table, after `Colonne:`, when the extract of the Citation has headings that were not quoted. It SHALL show no such line otherwise, nor under a citation not verified.

#### Scenario: Row of a table
- **GIVEN** an answer that quotes the row `| Tour | 95 km | 115 km |` without the headings
- **WHEN** it is shown
- **THEN** under the words there is `Colonne: Modalità, VB-10, VB-10 X`

#### Scenario: Headings quoted, or no table
- **WHEN** the words quoted have the headings, or are in a sentence
- **THEN** there is no such line

#### Scenario: Many long headings
- **GIVEN** a table with twelve long headings
- **WHEN** its source is shown on a narrow screen
- **THEN** the line wraps, and the page does not scroll sideways
