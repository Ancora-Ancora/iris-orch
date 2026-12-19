# Spec Delta

## MODIFIED Requirements

### Requirement: Context over budget in a run
When the Context of a request does not fit the Context budget, not even after a compaction and a Restart, the Run SHALL NOT send it and SHALL stop as error, keeping the Turns already done, with the tokens needed and the budget in the stop detail and the program's final answer. At the request that follows a Denial the Run SHALL stop as denied instead, with the fixed final answer.

#### Scenario: Budget exceeded at the first request (AC8)
- **GIVEN** an identity larger than the Context budget
- **WHEN** a Run starts
- **THEN** no request is sent and the Run stops as error with 0 Turns
- **AND** the final answer says that the context does not fit and that no action was taken

#### Scenario: Budget exceeded after some turns
- **GIVEN** a Run that saved a note and whose second request does not fit the budget, not even from a clean Context
- **WHEN** the Run ends
- **THEN** it stops as error with 1 Turn, the note stays saved and the final answer lists it as done

#### Scenario: Budget exceeded after a denial
- **GIVEN** a denied message, and a budget that the final request does not fit, not even from a clean Context
- **WHEN** the Run ends
- **THEN** no further request is sent, the Run stops as denied and the final answer says that the action was not performed
