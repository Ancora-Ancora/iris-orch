# configuration

## ADDED Requirements

### Requirement: Which web search
`IRIS_WEB_SEARCH` SHALL choose the search: `simulated`, the default, or `openai`. Any other value SHALL stop the start of every command, and `openai` without an OpenAI key that of a command that offers the Tool, with an error naming the setting. Demos and the evaluation suite SHALL always use the simulated one.

#### Scenario: Default
- **WHEN** nothing is set and an OpenAI key is there
- **THEN** the search is the simulated one

#### Scenario: Not valid
- **WHEN** `IRIS_WEB_SEARCH` is `google`
- **THEN** the command ends with an error naming it, before any request

#### Scenario: No key for the real one
- **WHEN** `IRIS_WEB_SEARCH` is `openai` and there is no OpenAI key
- **THEN** the command ends with an error naming what is missing, before any request
