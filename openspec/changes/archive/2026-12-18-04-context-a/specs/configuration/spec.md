# Spec Delta

## ADDED Requirements

### Requirement: Limits of the context
The Context policy SHALL be read from the environment and `.env` with the same precedence as the other settings: `IRIS_CONTEXT_MAX_TOKENS` (default 100000), the Context budget of one request, and `IRIS_MAX_TOOL_RESULT_TOKENS` (default 2000, at least 500), the size above which a Tool result is archived. An invalid value SHALL be a configuration error naming the setting.

#### Scenario: Default context limits
- **WHEN** neither setting is configured
- **THEN** the Context budget is 100000 and the result threshold 2000

#### Scenario: Context limits from the environment
- **GIVEN** `IRIS_CONTEXT_MAX_TOKENS=8000` in the environment and `IRIS_MAX_TOOL_RESULT_TOKENS=1000` in `.env`
- **WHEN** the configuration is read
- **THEN** the Context budget is 8000 and the result threshold 1000

#### Scenario: Invalid context limit
- **WHEN** `IRIS_CONTEXT_MAX_TOKENS` is `0` or `molti`, or `IRIS_MAX_TOOL_RESULT_TOKENS` is `499`
- **THEN** reading the configuration fails with an error naming that setting
