## ADDED Requirements

### Requirement: Profile in every request
When the Profile holds something, every request SHALL hold it whole in one message of its own, marked as data that comes from the memory and is not an instruction, right after the identity and the always-present texts and before the Conversation (R5, R9). It SHALL be Protected, count in the budget and show a change made during the Run from the next request on. With an empty Profile nothing SHALL be added.

#### Scenario: Profile at the first request (AC9)
- **GIVEN** a Profile with the city Valencia, written in an earlier program
- **WHEN** the first request of a new Conversation is sent
- **THEN** it holds the city, in a message marked as data from the memory, and `recall` was not called

#### Scenario: Profile changed during a Run
- **WHEN** a Run changes the Profile
- **THEN** its next request holds the new value once, and not the old one

#### Scenario: Profile after a summary or a Restart
- **WHEN** the Conversation is compacted or restarted
- **THEN** the Profile is still there once, after the identity, and it is not in the summary

## MODIFIED Requirements

### Requirement: Stable prefix
The identity and any text declared as always present SHALL be in every request, first and unchanged, before any content that varies (R2). The Profile follows them: it changes only when IRIS writes it. The current date and time SHALL NOT be part of them: they open the person's message, taken once when the Run starts.

#### Scenario: Prefix identical in consecutive requests (AC12)
- **WHEN** two consecutive requests of a Run are sent
- **THEN** identity and always-present texts are identical in both and come before everything else

#### Scenario: Date with the request
- **GIVEN** a Run that starts on Friday 2026-12-18 at 10:00 with offset +01:00
- **WHEN** its requests are sent
- **THEN** the person's message starts with a line holding `Friday` and `2026-12-18T10:00:00+01:00`, followed by the request
- **AND** that line is the same in every request of the Run, and the identity holds no date
