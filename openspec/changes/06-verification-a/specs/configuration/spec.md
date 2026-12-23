# configuration

## ADDED Requirements

### Requirement: Spending limits and prices
`IRIS_BUDGET_MAX_TOKENS` and `IRIS_BUDGET_MAX_COST` SHALL limit each Run, and `IRIS_PRICES` SHALL give the price of the models as `model=input/output`, separated by commas, in dollars per million tokens. All unset by default. A value that cannot be read SHALL be a configuration error that names the setting.

#### Scenario: Prices read
- **GIVEN** `IRIS_PRICES=gpt-6-luna=0.10/0.40,altro=1/2`
- **WHEN** the configuration is read
- **THEN** both models have their exact prices

#### Scenario: Value that cannot be read
- **WHEN** `IRIS_PRICES` is `gpt-6-luna=poco`, or `IRIS_BUDGET_MAX_COST` is `0` or `-1`
- **THEN** reading the configuration fails naming that setting
