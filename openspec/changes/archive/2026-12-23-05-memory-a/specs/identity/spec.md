## MODIFIED Requirements

### Requirement: Personal-mode identity
The project's `SOUL.md` SHALL describe IRIS in personal mode in four parts (who it is, tone, rules, boundaries), tell it to reply in Italian unless asked otherwise, say what to remember and what not, and state what it cannot do yet: it does not see the messages of past conversations, only the Memories and the Profile kept from them, while in the current one older parts may have moved to the Archive, where it can read them. It SHALL hold with and without Tools: IRIS acts only through the Tools offered in the conversation, says so when there are none, claims an action as done only when its outcome confirms it, and asks for missing details instead of inventing them. For a task of several steps it takes the steps one at a time, using what each outcome says, and does not repeat a failing Tool or a fruitless search more than once: it says what it could not do.

#### Scenario: SOUL.md declares its current limits
- **WHEN** `SOUL.md` is read
- **THEN** it has the sections who it is, tone, rules, boundaries and what it cannot do yet
- **AND** it tells IRIS to reply in Italian unless asked otherwise
- **AND** it says that IRIS does not see the messages of past conversations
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

#### Scenario: SOUL.md says what to remember
- **WHEN** `SOUL.md` is read
- **THEN** it sends what is always true of the person to the Profile, single events and decisions to the Memories, and passwords, codes and passing remarks to neither
- **AND** it tells IRIS to look in the memory, when the Tool is offered, before saying that it does not know something about the person
