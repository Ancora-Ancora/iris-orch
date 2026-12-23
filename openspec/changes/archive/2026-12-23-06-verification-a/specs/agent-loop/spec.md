# agent-loop

## ADDED Requirements

### Requirement: Run budget in the loop
A loop given a Run budget SHALL charge it with every answer of the model and ask it before every request. When it is used up the Run SHALL stop as max cost with the reason, without sending the request (R14). After a Denial with the budget used up the last request SHALL be skipped, as for the other limits. Without a budget nothing changes.

#### Scenario: Limit in money reached (AC16)
- **GIVEN** a limit of 0.0002, sample prices and a model that always asks for a Tool with a fixed usage of 0.00014
- **WHEN** a Run starts
- **THEN** it stops as max cost after two requests, the budget tells the limit in money, and the cost is the sum done by hand

#### Scenario: Budget shared and used up by another
- **GIVEN** a budget that another component used up
- **WHEN** a Run starts
- **THEN** no request is sent and it stops as max cost
