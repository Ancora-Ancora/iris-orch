# completion-check Specification

## Purpose
How IRIS declares a task finished and how the declaration is checked, with evidence, registered checks and a judge, before it is believed.

## Requirements

### Requirement: Declaration of completion
The model declares a task finished with `[GOAL_COMPLETE]` in its final message. It SHALL count only there: not in a Tool result, a document or a message of the person (R9). It SHALL be a declaration, never a proof. No answer shown to the person, in a command or in the page, SHALL hold it, while the record of the Run, and so its Trace, keeps it.

#### Scenario: Marker only in a Tool result (AC11)
- **GIVEN** a Run whose Tool returned the marker and whose final message has none
- **WHEN** it is verified
- **THEN** the outcome is incomplete

#### Scenario: Answer shown (AC15)
- **WHEN** the final message is `Fatto. [GOAL_COMPLETE]`
- **THEN** the terminal, the chat and the page show `Fatto.` and the final message of the Run is unchanged

### Requirement: Three outcomes
A verification SHALL end as completed, incomplete or failed (R13). Without the marker, or with a Run not ended regularly, it is incomplete. With the marker and a level not passed it is failed. It SHALL carry the identifier of the Run, the failures in the order of the levels, and a feedback written for the model, empty when completed.

#### Scenario: No marker (AC10)
- **GIVEN** a Run with the right answer and no marker
- **THEN** the outcome is incomplete

#### Scenario: Stopped at a limit (AC10)
- **GIVEN** a Run stopped at its Turn limit with the marker in its final message
- **THEN** the outcome is incomplete

### Requirement: Evidence in the Run
With the marker, no call SHALL be left denied or failed without a later success of the same Tool in the same Run (R10). Each Tool left so SHALL be named in the failures. Later levels SHALL NOT be tried.

#### Scenario: Failed call (AC9)
- **GIVEN** a Run with a failed call to `save_note` and `Fatto. [GOAL_COMPLETE]`
- **WHEN** it is verified with a rubric
- **THEN** it is failed, the failures name `save_note`, and the judge is not asked

#### Scenario: Failed, then done
- **GIVEN** a call that failed and a later one of the same Tool that succeeded
- **THEN** the evidence holds

### Requirement: Registered checks
A Goal SHALL be able to declare functions that read the Run or, by closure, the state, and return an outcome and a message (R11). All SHALL be run, and the message of each one failed SHALL enter the failures. A check that raises is a failed one.

#### Scenario: Failed check stops before the judge (AC12)
- **GIVEN** two checks that fail and a rubric
- **THEN** both messages are in the feedback, the outcome is failed and the judge received no request

### Requirement: Judgement on a rubric
Only when evidence and checks hold, a judge model SHALL give a verdict and a reason for each criterion of the Goal (R12). The code SHALL compute the total: passed only if all are. Goal, answer and Trace SHALL reach the judge as data. A judge that is missing, cannot be reached, or does not answer on exactly those criteria SHALL leave the task not completed.

#### Scenario: One criterion of three (AC13)
- **GIVEN** a simulated judge that fails one criterion of three
- **THEN** the outcome is failed and the feedback holds the criterion and the reason

#### Scenario: All passed (AC13)
- **WHEN** the simulated judge passes every criterion
- **THEN** the outcome is completed and the feedback is empty

#### Scenario: Criteria not those asked
- **GIVEN** a judge that leaves out a criterion at every attempt
- **THEN** the outcome is failed and says that the judgement was not had

### Requirement: The judge spends the budget of the Run
The requests of the judge SHALL be charged to the Run budget it is given; used up, it SHALL NOT be asked and the task SHALL NOT be completed (R12, R15).

#### Scenario: Charged (AC14)
- **WHEN** the judge answers using 460 tokens
- **THEN** the budget counts them

#### Scenario: Budget used up (AC14)
- **GIVEN** a budget used up
- **THEN** no request is sent and the outcome is not completed
