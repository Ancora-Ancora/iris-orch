# context Specification

## Purpose

Decides what the model receives in each request of a Run: a Context built anew by one owner, kept within a budget and measured, with oversized Tool results moved whole to an Archive the model can read in portions.

## Requirements

### Requirement: One owner of the context
The Context of every request of a Run SHALL be built anew from the identity, the person's request and the Turns recorded so far, in that order; the loop SHALL NOT keep messages of its own (R1).

#### Scenario: Context rebuilt from the turns (AC5)
- **GIVEN** a Run with two Turns, each with a call and its outcome
- **WHEN** the Context of the third request is built
- **THEN** it holds the identity, the request, then each Turn's answer with its calls followed by their outcomes
- **AND** building it again from the same Turns gives the same Context

### Requirement: Stable prefix
The identity and any text declared as always present SHALL be in every request, first and unchanged, before any content that varies (R2). The current date and time SHALL NOT be part of them: they open the person's message, taken once when the Run starts.

#### Scenario: Prefix identical in consecutive requests (AC12)
- **WHEN** two consecutive requests of a Run are sent
- **THEN** identity and always-present texts are identical in both and come before everything else

#### Scenario: Date with the request
- **GIVEN** a Run that starts on Friday 2026-12-18 at 10:00 with offset +01:00
- **WHEN** its requests are sent
- **THEN** the person's message starts with a line holding `Friday` and `2026-12-18T10:00:00+01:00`, followed by the request
- **AND** that line is the same in every request of the Run, and the identity holds no date

### Requirement: Extra items
The Context SHALL accept extra items ordered by relevance by whoever provides them, and SHALL place at most the first 5 just before the person's message. When the budget is short it SHALL drop them from the last, before reporting that the Context does not fit (R5).

#### Scenario: More items than the limit
- **WHEN** 7 extra items are given and the budget has room
- **THEN** the Context holds the first 5, in their order

#### Scenario: Budget short with extra items
- **GIVEN** 3 extra items and a budget with room for one of them
- **WHEN** the Context is built
- **THEN** it holds only the first item and stays within the budget

### Requirement: Context budget
No request SHALL exceed the Context budget, measured with the documented estimate and including the declarations of the Tools offered. When identity, request and Turns do not fit, the building SHALL fail with an explicit error naming the tokens needed and the budget, without removing anything (R9).

#### Scenario: Minimum over budget (AC8)
- **GIVEN** an identity and a request larger than the budget
- **WHEN** a Run starts
- **THEN** the building fails, no request is sent and the Run stops as error

#### Scenario: Tool declarations count
- **GIVEN** a Context that fits the budget only without the Tool declarations
- **WHEN** it is built with the Tools offered
- **THEN** the building fails

### Requirement: Context policy
Budget, result threshold and always-present texts SHALL be values given to the Context's owner; changing them SHALL change its behaviour without changing the loop (R6). A budget below 1, or a result threshold below 500 tokens, SHALL be refused.

#### Scenario: Policy changes the behaviour (AC6)
- **GIVEN** the same scripted model and a Tool result of about 1 500 tokens
- **WHEN** a Run goes with a threshold of 2 000 and another with a threshold of 1 000
- **THEN** the first sends the whole result and the second an Excerpt

### Requirement: Token estimate
Tokens SHALL be estimated with one rule, the same for every provider and every measure: the UTF-8 bytes of the text divided by 3, rounded up, plus a fixed amount per message and per call. The estimate needs no network and no provider.

#### Scenario: Estimate of a text
- **WHEN** a text of 300 plain letters and one of 100 characters of 3 bytes each are estimated
- **THEN** both give 100 tokens

### Requirement: Measures of the context
Each request sent SHALL be measured: its estimated tokens, and the prefix it reuses, that is the tokens of the leading messages identical to those of the previous request (R7). Peak and total of the Run SHALL be available from these measures, without new fields in the Run record.

#### Scenario: Prefix reused within a run
- **WHEN** a Run sends three requests with the same Tools offered
- **THEN** the first reuses 0 tokens and each of the others reuses all the tokens of the request before it
- **AND** the peak is the size of the largest request and the total is their sum

#### Scenario: Tools withdrawn
- **WHEN** a request offers other Tools than the request before it, or none
- **THEN** the prefix it reuses is 0

### Requirement: Oversized results leave the context
A successful Tool result above the threshold SHALL NOT enter any request whole: it SHALL be archived whole, once, and replaced by an Excerpt of at most about 200 tokens of its first lines, with the reference, the number of lines, the total size and how to read on (R10). The call keeps its outcome, and the Run record keeps the whole result.

#### Scenario: Excerpt instead of the result (AC9)
- **GIVEN** a Tool that returns a text of about 5 000 tokens
- **WHEN** the Run goes on
- **THEN** no request holds the whole text, and the call's outcome holds the Excerpt with reference and size
- **AND** the trace holds the whole text

#### Scenario: Archived once (AC14)
- **WHEN** four more requests follow the oversized result in the same Run
- **THEN** the Archive holds one copy and every request shows the same reference

#### Scenario: Result at the threshold
- **WHEN** a result measures exactly the threshold
- **THEN** it enters the Context whole

### Requirement: Failed archiving changes nothing
When a result cannot be archived, it SHALL stay whole in the Context, with a logged warning; if the Context then exceeds the budget, the budget rule applies.

#### Scenario: Archive that fails
- **GIVEN** an Archive that fails when saving
- **WHEN** an oversized result arrives
- **THEN** the next request holds the whole result and no Excerpt

### Requirement: Reading the archive
A portion of an archived text SHALL be readable by reference, first line and number of lines, as the same lines that were archived (R11). Lines longer than 200 characters SHALL be split when archived, and the Excerpt says so. The Archive lasts as long as the command and holds only its own content.

#### Scenario: Lines identical to the original (AC9)
- **GIVEN** an archived text of 400 lines
- **WHEN** lines 35 to 39 are read
- **THEN** the 5 lines are identical to the original ones and nothing is added to them

#### Scenario: Text on a single line (AC14)
- **GIVEN** an archived text of 20 000 characters on one line
- **WHEN** it is read in portions, each from where the previous one ended
- **THEN** the portions, joined without their line breaks, give the original text

### Requirement: Bounded reads
A read SHALL never exceed the result threshold: a larger portion SHALL be cut at a whole line, and the text SHALL end by saying that it was cut and from which line to go on.

#### Scenario: Portion larger than the threshold (AC14)
- **WHEN** 400 lines of about 30 tokens each are asked for with a threshold of 2 000 tokens
- **THEN** the text measures at most 2 000 tokens, says it was cut and names the line to go on from
- **AND** reading from that line gives the lines that follow, with none lost or repeated

### Requirement: Explicit errors of the archive
Reading an unknown reference, or from a line past the end of the text, SHALL be an explicit error, never an empty text.

#### Scenario: Unknown reference (AC13)
- **WHEN** the model asks to read a reference that does not exist
- **THEN** the call's outcome is an error saying that the reference is unknown

#### Scenario: Line past the end
- **WHEN** a text of 400 lines is read from line 400, counting from 0
- **THEN** the outcome is an error saying how many lines it has

### Requirement: Live run of the archive
A Live run SHALL exist, apart from the tests, in which the model finds a detail in the middle of an archived result, through each Provider with credentials. Its outcome, estimated tokens and tokens reported by the provider SHALL be recorded.

#### Scenario: Live archive run stays out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** the Live run is not executed
- **AND** it is available for each Provider when Live runs are requested
