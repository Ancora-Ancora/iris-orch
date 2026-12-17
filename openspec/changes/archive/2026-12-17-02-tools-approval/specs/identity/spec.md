# Spec Delta

## MODIFIED Requirements

### Requirement: Personal-mode identity
The project's `SOUL.md` SHALL describe IRIS in personal mode in four parts (who it is, tone, rules, boundaries), tell it to reply in Italian unless asked otherwise, and state what it cannot do yet: no memory of past conversations. It SHALL hold with and without Tools: IRIS acts only through the Tools offered in the conversation, says so when there are none, claims an action as done only when its outcome confirms it, and asks for missing details instead of inventing them.

#### Scenario: SOUL.md declares its current limits
- **WHEN** `SOUL.md` is read
- **THEN** it has the sections who it is, tone, rules, boundaries and what it cannot do yet
- **AND** it tells IRIS to reply in Italian unless asked otherwise
- **AND** it says that IRIS has no memory of past conversations

#### Scenario: SOUL.md holds with and without tools
- **WHEN** `SOUL.md` is read
- **THEN** it tells IRIS to act only through the Tools offered in the conversation and to say so when it has none
- **AND** it tells IRIS to report a denied or failed action as not done, and to ask for a missing detail
- **AND** it does not state that IRIS has no tools or takes no actions
