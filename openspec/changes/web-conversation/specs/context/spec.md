# Spec Delta

## MODIFIED Requirements

### Requirement: Conversation of several runs
In a Conversation, the Context of a Run SHALL hold, before its own request, the earlier Runs in order: each request, the calls with their outcomes, and the final answer of the Run record, the program's own answers included. A page may show the person an answer of the program in other words of the same meaning. A call proposed but never handled SHALL be left out. A Run that stopped as error stays in the Conversation.

#### Scenario: Second request sees the first
- **GIVEN** a Conversation whose first Run saved a note and answered
- **WHEN** the first request of the second Run is sent
- **THEN** it holds the identity, the first request, the call with its outcome, the first answer, then the second request

#### Scenario: Answer written by the program
- **GIVEN** a first Run stopped by the turn limit
- **WHEN** the second Run starts
- **THEN** its Context holds the final answer that the program wrote for the first
