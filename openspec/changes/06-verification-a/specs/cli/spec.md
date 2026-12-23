# cli

## ADDED Requirements

### Requirement: Telemetry command
`python -m iris.runtime.telemetry` SHALL print the summary of the last 7 days, or of `--days N`, and the latest 20 Runs; followed by the start of an identifier, the Trace of that Run Turn by Turn. It SHALL need no key. An identifier that matches no Run, or more than one, SHALL be an error with exit code 1.

#### Scenario: Summary and list
- **GIVEN** two recorded Runs
- **WHEN** the command runs
- **THEN** it prints the totals and one line for each, the latest first

#### Scenario: One Trace (AC7)
- **WHEN** it runs with the first 8 characters of an identifier
- **THEN** it prints each Turn with its calls, arguments, outcomes and tokens

#### Scenario: Identifier unknown or not enough
- **WHEN** the characters match no Run, or two
- **THEN** it says which and exits with 1

### Requirement: Budget demo without a key
`python -m iris.demo_verifica budget` SHALL show, without network or credentials, a Run that stops at a limit in money with the sum done by hand, a second charge refused with the budget unchanged, and a model without a price.

#### Scenario: Budget in the demo (AC16, AC17, AC18)
- **WHEN** the demo runs
- **THEN** it shows max cost after two requests, the refusal of the later charge and an unknown cost
