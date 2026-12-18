# Spec Delta

## ADDED Requirements

### Requirement: Limits of a run
The limits of a Run SHALL be read like the other settings, with the same precedence: `IRIS_MAX_TURNS` (default 8), `IRIS_MAX_SECONDS` and `IRIS_MAX_TOKENS` (unset: no limit). A value that is not a whole number greater than 0 SHALL be a configuration error naming the setting.

#### Scenario: Default limits
- **WHEN** no limit is configured
- **THEN** the turn limit is 8 and there is no time or token limit

#### Scenario: Limits from the environment
- **GIVEN** `IRIS_MAX_TURNS=3` and `IRIS_MAX_SECONDS=30` in the environment and `IRIS_MAX_TURNS=5` in `.env`
- **WHEN** the configuration is read
- **THEN** the turn limit is 3 and the time limit 30 seconds

#### Scenario: Invalid limit
- **WHEN** `IRIS_MAX_TOKENS` is `0`, `-5` or `molti`
- **THEN** reading the configuration fails with an error naming `IRIS_MAX_TOKENS`
