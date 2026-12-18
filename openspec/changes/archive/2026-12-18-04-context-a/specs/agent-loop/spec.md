# Spec Delta

## ADDED Requirements

### Requirement: Context over budget in a run
When the Context of a request does not fit the Context budget, the Run SHALL NOT send it and SHALL stop as error, keeping the Turns already done, with the tokens needed and the budget in the stop detail and the program's final answer. At the request that follows a Denial the Run SHALL stop as denied instead, with the fixed final answer.

#### Scenario: Budget exceeded at the first request (AC8)
- **GIVEN** an identity larger than the Context budget
- **WHEN** a Run starts
- **THEN** no request is sent and the Run stops as error with 0 Turns
- **AND** the final answer says that the context does not fit and that no action was taken

#### Scenario: Budget exceeded after some turns
- **GIVEN** a Run that saved a note and whose second request does not fit the budget
- **WHEN** the Run ends
- **THEN** it stops as error with 1 Turn, the note stays saved and the final answer lists it as done

#### Scenario: Budget exceeded after a denial
- **GIVEN** a denied message, and a budget that the final request does not fit
- **WHEN** the Run ends
- **THEN** no further request is sent, the Run stops as denied and the final answer says that the action was not performed

## MODIFIED Requirements

### Requirement: The loop pursues a request
A Run SHALL send the request with every registered Tool, handle the calls the model proposes, give their outcomes back to the model with the earlier messages, and repeat with a new Turn until the Run stops (R1). A Turn SHALL be one request to the model, the calls it proposes and their outcomes. What the model receives is the Context built for that request, as `context` says.

#### Scenario: Task of two steps (AC1)
- **GIVEN** a model that asks for a search, then for a note on its result, then answers
- **WHEN** a Run starts with a request
- **THEN** the search runs before the note, with no question to the person
- **AND** the Run has 3 Turns and stops as completed with the model's answer

#### Scenario: Earlier turns stay in the conversation
- **GIVEN** a model that asks for a Tool in two Turns, with results below the result threshold
- **WHEN** the third request is sent
- **THEN** it holds, in order, the identity, the request, both answers with their calls and both calls' outcomes

#### Scenario: Answer without calls at once
- **WHEN** the model answers the first request without calls and with finish reason `stop`
- **THEN** the Run has 1 Turn and stops as completed, and its final answer is the model's text
