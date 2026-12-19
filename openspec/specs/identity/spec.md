# identity Specification

## Purpose

The Identity states who IRIS is (tone, behavioural rules, boundaries) in a versioned file, loaded into the system prompt of every conversation, so that IRIS's behaviour changes by replacing that file, never the code.

## Requirements

### Requirement: Identity loaded from a versioned file
The Identity SHALL live in a versioned file, `SOUL.md` by default, and its content SHALL be read afresh and placed in the system prompt of every conversation, unaltered apart from surrounding whitespace (R4).

#### Scenario: Identity content is in the system prompt (AC4)
- **GIVEN** an identity file with a given text
- **WHEN** a question is asked
- **THEN** the system message sent to the model contains that text

#### Scenario: Edited identity is picked up on the next conversation
- **GIVEN** the identity file is edited between two questions
- **WHEN** the second question is asked
- **THEN** its system message holds the edited text

### Requirement: Missing or empty identity is an error
A missing or empty identity file SHALL fail with an error naming the file, and no model call SHALL be made.

#### Scenario: Missing identity file
- **WHEN** the configured identity file does not exist
- **THEN** an error names the file
- **AND** no model call is made

#### Scenario: Empty identity file
- **WHEN** the configured identity file is empty or only whitespace
- **THEN** an error names the file
- **AND** no model call is made

### Requirement: Identity resolution
An identity path given explicitly SHALL be resolved against the current directory; the default `SOUL.md` SHALL be resolved against the project root, so the default works from any directory.

#### Scenario: Default identity from another directory
- **GIVEN** the current directory is not the project root
- **WHEN** a question is asked with no identity configured
- **THEN** the project's `SOUL.md` is loaded

#### Scenario: Explicit relative identity
- **WHEN** a relative identity path is given
- **THEN** it is read relative to the current directory

### Requirement: Observable effect of the identity
Replacing the identity file SHALL change the agent's behaviour with the same code and the same question (R5).

#### Scenario: Two identities, two markers (AC5)
- **GIVEN** test identity A, which declares the marker `PERSONALE`, and test identity B, which declares the marker `UFFICIO`
- **WHEN** the same question is asked first with A, then with B, without touching the code
- **THEN** the system prompts sent contain identity A and identity B respectively
- **AND** in a live run the answer with A contains `PERSONALE` and the answer with B contains `UFFICIO`

### Requirement: Personal-mode identity
The project's `SOUL.md` SHALL describe IRIS in personal mode in four parts (who it is, tone, rules, boundaries), tell it to reply in Italian unless asked otherwise, and state what it cannot do yet: no memory of past conversations, while in the current one older parts may have moved to the Archive, where it can read them. It SHALL hold with and without Tools: IRIS acts only through the Tools offered in the conversation, says so when there are none, claims an action as done only when its outcome confirms it, and asks for missing details instead of inventing them. For a task of several steps it takes the steps one at a time, using what each outcome says, and does not repeat a failing Tool or a fruitless search more than once: it says what it could not do.

#### Scenario: SOUL.md declares its current limits
- **WHEN** `SOUL.md` is read
- **THEN** it has the sections who it is, tone, rules, boundaries and what it cannot do yet
- **AND** it tells IRIS to reply in Italian unless asked otherwise
- **AND** it says that IRIS has no memory of past conversations
- **AND** it does not say that each request stands alone

#### Scenario: SOUL.md holds with and without tools
- **WHEN** `SOUL.md` is read
- **THEN** it tells IRIS to act only through the Tools offered in the conversation and to say so when it has none
- **AND** it tells IRIS to report a denied or failed action as not done, and to ask for a missing detail
- **AND** it does not state that IRIS has no tools or takes no actions

#### Scenario: SOUL.md for tasks of several steps
- **WHEN** `SOUL.md` is read
- **THEN** it tells IRIS to take a task's steps one at a time, using each outcome
- **AND** it tells IRIS not to repeat a failing Tool or a fruitless search more than once, and to say what it could not do

#### Scenario: SOUL.md for a long conversation
- **WHEN** `SOUL.md` is read
- **THEN** it tells IRIS to look up a missing detail of this Conversation in the Archive, when a summary or a Handoff names a reference and the Tool is offered, before saying that it does not know
