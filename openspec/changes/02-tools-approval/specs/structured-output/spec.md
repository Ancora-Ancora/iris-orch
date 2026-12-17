# Spec Delta

## MODIFIED Requirements

### Requirement: No field left unset
Every field of every shape SHALL be mandatory, with no default value, and every text SHALL hold at least one visible character (AC6). Lists MAY be empty but SHALL be present.

#### Scenario: Missing field (AC6)
- **GIVEN** a JSON object for any declared shape with one field removed
- **WHEN** it is validated
- **THEN** it fails with an error naming that field

#### Scenario: Null or blank value (AC6)
- **WHEN** a field holds `null`, or a text field holds only spaces or only characters that show nothing, such as `U+200D` or `U+3164`
- **THEN** validation fails with an error naming that field

#### Scenario: Explicit empty list
- **WHEN** an agent's answer holds `"actions": []`, or a note holds `"tags": []`
- **THEN** it is accepted

### Requirement: Strict conversion
Validation SHALL refuse unknown fields and values of the wrong type, without converting them, and SHALL report every problem found, up to the limit on errors, each with the field it concerns, or the position when the text is not JSON (R2).

#### Scenario: Unknown field
- **WHEN** the JSON holds a field the shape does not declare
- **THEN** validation fails with an error naming that field

#### Scenario: Wrong type is not converted
- **WHEN** an agent's answer holds `"needs_approval": "yes"`
- **THEN** validation fails with an error naming `needs_approval`

#### Scenario: All problems in one error
- **WHEN** the JSON misses one field and has a wrong type in another
- **THEN** the one error names both fields

## ADDED Requirements

### Requirement: Invisible characters refused
A text SHALL NOT hold characters a reader cannot see: control characters other than line feed and tab, line and paragraph separators, unpaired surrogates and format characters, direction controls included. The two joiners `U+200C` and `U+200D`, which emoji and some languages need, SHALL be accepted. The error SHALL name the field and the character's code; the text SHALL NOT be cleaned silently.

#### Scenario: Character refused
- **WHEN** a text holds `U+200B`, `U+0000`, `U+001C`, `U+202E` or `U+2028`
- **THEN** validation fails with an error naming the field and that code

#### Scenario: Visible text accepted
- **WHEN** a text holds accented letters, several lines, a tab or an emoji made with joiners
- **THEN** it is accepted unchanged

### Requirement: Duplicate keys refused
A JSON object holding the same key twice, at any depth, SHALL be an error naming the key, never a silent choice between the two values.

#### Scenario: Key repeated
- **WHEN** an agent's answer holds `"needs_approval": true` and then `"needs_approval": false`
- **THEN** validation fails with an error naming `needs_approval`

#### Scenario: Key repeated in a nested object
- **WHEN** an object inside the JSON holds the same key twice
- **THEN** validation fails with an error naming that key

### Requirement: Limit on errors
An error SHALL report at most the first 10 problems, each cut to 200 characters, followed by the number of those left out.

#### Scenario: Few problems
- **WHEN** the JSON has 10 problems
- **THEN** the error names all of them

#### Scenario: Many problems
- **WHEN** the JSON has 20000 wrong list items
- **THEN** the error names the first 10 and says that 19990 more were found
- **AND** it is shorter than 2500 characters

#### Scenario: One very long problem
- **WHEN** an unknown field has a name of 100000 characters
- **THEN** the error holds at most its first 200 characters, marked as cut
