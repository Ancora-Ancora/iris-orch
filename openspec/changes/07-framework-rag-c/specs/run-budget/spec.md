# run-budget

## ADDED Requirements

### Requirement: Fees of a search
A real search SHALL charge the budget of its Run with the tokens it used and with its fee for each search made. With the budget already used up it SHALL NOT be sent. A cost already unknown SHALL stay unknown.

#### Scenario: Tokens and fee
- **GIVEN** a model with a price and a search that made two queries
- **WHEN** it ends
- **THEN** the cost is that of its tokens plus two fees

#### Scenario: Budget used up
- **GIVEN** a budget already used up
- **WHEN** a search is asked
- **THEN** no request is sent and its outcome is failed

#### Scenario: Limit reached by a search
- **GIVEN** a limit in money that the fee exceeds
- **WHEN** the search ends
- **THEN** its result is kept and the Run stops as max cost before the next request
