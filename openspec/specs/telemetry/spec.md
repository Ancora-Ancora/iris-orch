# telemetry Specification

## Purpose
What IRIS did for each request and what it cost, kept in the local file: the measures of a period and the Trace of each Run.

## Requirements

### Requirement: Every Run recorded
Each finished Run of the commands that keep SHALL be recorded for its Owner in the local file: its Trace, its request, the model, tokens, duration, Turns, Stop reason and cost (R6). A Run that cannot be recorded SHALL be told and SHALL NOT change the answer. A Run cut short by an interruption, a fault or a new Conversation is not finished and is not recorded.

#### Scenario: Recorded and found again
- **GIVEN** a Run of two Turns with a Tool, ended
- **WHEN** another program looks for it by the start of its identifier
- **THEN** its request, Turns, calls, outcomes, tokens and Stop reason are the same (AC7)

#### Scenario: File that cannot be written
- **WHEN** a Run ends and the file cannot be written
- **THEN** the answer is shown and a warning says that the Run is not recorded

#### Scenario: Two Owners
- **GIVEN** Runs of A and of B in the same file
- **WHEN** A asks for the summary, the list or a Trace of B
- **THEN** nothing of B is there

### Requirement: Summary of a period
The summary SHALL count the Runs ended in the period that closes now: how many, input and output tokens, median and maximum duration, mean Turns, how many for each Stop reason, and the known cost with the number of Runs whose cost is unknown (R6).

#### Scenario: Only the period
- **GIVEN** Runs ended 1, 2 and 40 days ago, on a simulated clock
- **WHEN** the summary of 7 days is asked
- **THEN** it counts two, with their median, maximum, mean and tokens

#### Scenario: Unknown cost
- **GIVEN** two Runs with a cost and one without
- **WHEN** the summary is asked
- **THEN** it gives the sum of the two and says that one is unknown

#### Scenario: No Run
- **WHEN** no Run ended in the period
- **THEN** the counts are zero and durations and mean are absent
