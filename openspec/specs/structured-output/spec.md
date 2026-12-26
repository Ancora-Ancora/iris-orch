# structured-output Specification

## Purpose

Turns the model's text into validated domain data that other code can use, and lets IRIS correct its own malformed answers within a limit.

## Requirements

### Requirement: Domain shapes
The system SHALL declare the shape of the data IRIS produces and handles (R1): a note (`id`, `content`, `tags`, `created_at`), a reminder (`id`, `text`, `due_at`, `done`), a Contact (`id`, `name`, `channel`, `address`) and the agent's answer (`message`, `actions`, `needs_approval`).

#### Scenario: Conforming output becomes data (AC1)
- **GIVEN** a JSON object for each declared shape with every field valid
- **WHEN** it is validated against that shape
- **THEN** the typed value is returned with the same content
- **AND** no error is returned

#### Scenario: Channels of a contact
- **WHEN** a Contact is validated with channel `email`, `telegram` or `phone`
- **THEN** it is accepted
- **AND** any other channel is an error naming the `channel` field and the allowed values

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

### Requirement: Dates carry their offset
Every date SHALL be an ISO 8601 date and time with its UTC offset, so that it names one instant.

#### Scenario: Date with offset
- **WHEN** a reminder has `due_at` `2026-12-16T10:00:00+01:00`
- **THEN** it is accepted as that instant

#### Scenario: Date without offset
- **WHEN** a reminder has `due_at` `2026-12-16T10:00:00`
- **THEN** validation fails with an error on `due_at` saying the timezone is missing

#### Scenario: Value that is not a date
- **WHEN** a reminder has `due_at` `domani`, `1765000000` or `"1765000000"`
- **THEN** validation fails with an error on `due_at`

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

### Requirement: Malformed output is a recoverable error
Converting the model's text SHALL return either the validated value or a descriptive one-line error, and SHALL never raise, whatever the text (R2).

#### Scenario: Malformed text does not raise (AC2)
- **WHEN** the text is empty, prose, truncated JSON, a JSON array or very deeply nested JSON
- **THEN** no exception is raised
- **AND** no value and a non-empty one-line error are returned

### Requirement: Markdown code block tolerated
Text consisting of exactly one Markdown code block, unlabelled or labelled `json`, SHALL be validated on the block's content; any text around the JSON or the block SHALL be an error.

#### Scenario: JSON in a code block
- **WHEN** the model answers with valid JSON inside one code block and nothing else
- **THEN** it is accepted

#### Scenario: Sentence around the JSON
- **WHEN** a sentence comes before or after the JSON or its code block
- **THEN** validation fails with an error

### Requirement: Shape stated to the model
The system SHALL provide, for any declared shape, instructions for the model that contain that same shape, derived from its declaration, and ask for one JSON object and nothing else.

#### Scenario: Instructions follow the shape
- **WHEN** the instructions for the agent's answer are produced
- **THEN** they name `message`, `actions` and `needs_approval`, with the meaning of each
- **AND** they say that actions are proposed, not done

### Requirement: Correction with the error in context
When an Attempt fails validation, the next one SHALL send the same conversation followed by every earlier wrong answer and its error, not the identical request (R3). The caller's conversation SHALL NOT be modified.

#### Scenario: Corrected at the second attempt (AC3)
- **GIVEN** a simulated provider that answers first with malformed JSON, then with a conforming value
- **WHEN** a value is requested with a two-message conversation
- **THEN** the conforming value is returned after exactly two requests
- **AND** the second request holds four messages: the original two, the wrong answer as assistant, the error as user
- **AND** the caller's conversation still holds its two messages

#### Scenario: Conforming at the first attempt
- **GIVEN** a provider that answers with a conforming value
- **WHEN** a value is requested
- **THEN** exactly one request is sent, holding the caller's conversation unchanged

#### Scenario: Earlier errors stay in context
- **GIVEN** a limit of three and a provider whose first two answers are malformed in different ways
- **WHEN** a value is requested
- **THEN** the third request holds both wrong answers and both errors, in order

#### Scenario: Truncated answer
- **GIVEN** a malformed answer whose finish reason is `length`
- **WHEN** the next attempt is made
- **THEN** its error says that the answer was truncated and asks for a shorter one

#### Scenario: Empty answer
- **GIVEN** an answer with no text
- **WHEN** the next attempt is made
- **THEN** no message of the request is empty

### Requirement: Limit on attempts
The number of attempts SHALL be limited to a configurable total of requests, 2 by default (R4). Beyond it the failure SHALL reach the caller.

#### Scenario: Limit reached (AC4)
- **GIVEN** a provider that always answers with malformed output
- **WHEN** a value is requested with a limit of N
- **THEN** exactly N requests are sent
- **AND** the caller receives an explicit failure

#### Scenario: Default limit
- **GIVEN** a provider that always answers with malformed output
- **WHEN** a value is requested without a limit
- **THEN** exactly two requests are sent

#### Scenario: Invalid limit
- **WHEN** a value is requested with a limit below 1
- **THEN** it fails at once, before any request

### Requirement: History of a failure
The final failure SHALL carry every attempt in order, each with the model's text as received, its error, its tokens and its finish reason, and the total of the tokens the provider reported.

#### Scenario: History after the last attempt
- **GIVEN** a limit of two and two malformed answers with known token counts
- **WHEN** the failure reaches the caller
- **THEN** it holds two attempts with their original texts and errors
- **AND** its token total is the sum of the two

### Requirement: Provider failures are not retried
A failed provider call SHALL reach the caller unchanged and SHALL NOT count as malformed output.

#### Scenario: Provider failure during an attempt
- **GIVEN** a provider whose call fails
- **WHEN** a value is requested
- **THEN** that same failure reaches the caller after one request

### Requirement: One log line per attempt
Each attempt SHALL produce one log line with its number, the limit, its outcome, tokens and finish reason. The log SHALL NOT contain the model's text or the validation error.

#### Scenario: Log without the answer
- **GIVEN** a malformed answer containing a person's name, then a conforming one
- **WHEN** a value is requested with logging on
- **THEN** two lines are logged, the first as invalid and the second as valid
- **AND** neither contains the name

### Requirement: Recovery demo without a key
`python -m iris.demo_recupero` SHALL show the correction loop with a simulated provider, without network or credentials: by default a correction at the second attempt, with `esempi` the gallery of outputs, with `esaurito` the case that never converges.

#### Scenario: Default demo
- **WHEN** the command runs with no argument
- **THEN** it shows two messages in the first request and four in the second, with their roles, then a valid agent's answer
- **AND** the exit code is 0

#### Scenario: Gallery of outputs
- **WHEN** the command runs with `esempi`
- **THEN** it shows twelve outputs: ten refused, each with its error, and two accepted, the plain JSON and the one in a code block

#### Scenario: Exhausted attempts
- **WHEN** the command runs with `esaurito`
- **THEN** it shows three failed attempts, then that no valid output was obtained and the tokens spent
- **AND** the exit code is 0

### Requirement: Live runs of the correction
A Live run SHALL exist, apart from the tests, for a normal request and for a correction in which the first answer is a malformed one supplied by us and the next comes from the real model, through each provider with credentials. Its outcome SHALL be recorded.

#### Scenario: Live runs stay out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** neither live run is executed
- **AND** both are available for each provider when live runs are requested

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

### Requirement: Data from an image
Validated data SHALL be obtainable from messages with images, with the same schemas, attempts and errors as from text.

#### Scenario: Attempt after an error
- **GIVEN** a message with an image and a model whose first answer does not fit the schema
- **WHEN** the data are asked
- **THEN** the second attempt holds the image and the error, and the data are returned
