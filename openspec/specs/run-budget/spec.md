# run-budget Specification

## Purpose
What one Run may spend, in tokens and in money, counted exactly for everyone who asks the model on its behalf, and never opened again once used up.

## Requirements

### Requirement: Spending of a Run
A Run budget SHALL count the tokens and the money of every request to the model it is charged with, the money exactly, from the price of that model per million input and output tokens. It SHALL be possible to limit tokens, money or both; with no limit nothing stops (R14).

#### Scenario: Sum done by hand (AC16)
- **GIVEN** prices of 0.10 and 0.40 per million tokens
- **WHEN** two requests of 1000 input and 100 output tokens are charged
- **THEN** the cost is exactly 0.00028

#### Scenario: Summaries count
- **GIVEN** a Run budget and a Conversation that is compacted
- **WHEN** the model writes the summary
- **THEN** its tokens and its cost are charged too

### Requirement: Used up for good
A budget whose limit is reached SHALL stay used up: any later charge, whoever makes it, SHALL fail without recording anything, and SHALL NOT change what the budget tells (R15). It SHALL tell which limit was reached first.

#### Scenario: Second charge from elsewhere (AC17)
- **GIVEN** a budget used up by the loop
- **WHEN** another component charges it
- **THEN** it fails as used up and tokens, cost and limit reached are unchanged

### Requirement: Model without a price
The cost of a model without a price SHALL be unknown, never zero nor partial. With a limit in money the budget SHALL then be used up before the first request, with a reason that names the missing price (R14).

#### Scenario: Limit in money (AC18)
- **GIVEN** a limit in money and a model without a price
- **WHEN** a Run starts
- **THEN** no request is sent, it stops as max cost and the reason names the model and the missing price

#### Scenario: No limit in money (AC18)
- **GIVEN** no limit in money
- **WHEN** a request to a model without a price is charged, after one with a price
- **THEN** the cost is unknown and the tokens are counted

### Requirement: Fees of a search
A real search SHALL charge the budget of its Run with the tokens it used and with its fee for each search made. With the budget already used up it SHALL NOT be sent. A cost already unknown SHALL stay unknown. `iris.tools_hello`, which has no Run, SHALL charge its searches only.

#### Scenario: Tokens and fee
- **GIVEN** a model with a price and a search service that searched twice
- **WHEN** it ends
- **THEN** the cost is that of its tokens plus two fees

#### Scenario: Answer that cannot be read
- **WHEN** the service was paid and its answer is cut short or has an unknown form
- **THEN** the outcome is failed and what the service says it used is charged

#### Scenario: Budget used up
- **GIVEN** a budget already used up
- **WHEN** a search is asked
- **THEN** no request is sent and its outcome is failed

#### Scenario: Limit reached by a search
- **GIVEN** a limit in money that the fee exceeds
- **WHEN** the search ends
- **THEN** its result is kept and the Run stops as max cost before the next request
