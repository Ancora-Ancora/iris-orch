# Spec Delta

## MODIFIED Requirements

### Requirement: Command-line options
The entry point SHALL accept `--model` and `--identity` to override the configured model and identity for one run, and `--verbose` to print, after the answer, one line on standard error of the form `[provider=<provider> model=<model> identity=<file> tokens in=<n> out=<n> finish=<reason>]`, where `<provider>` is the name of the provider selected by configuration.

#### Scenario: Verbose line
- **GIVEN** a provider answering with 12 input tokens, 5 output tokens and finish reason `stop`
- **WHEN** the entry point runs with `--verbose` and the default provider, identity and model
- **THEN** standard output holds only the answer
- **AND** standard error holds `[provider=openai model=gpt-6-luna identity=SOUL.md tokens in=12 out=5 finish=stop]`

#### Scenario: Verbose line names the selected provider
- **GIVEN** the configured provider is `anthropic` and no model is configured
- **WHEN** the entry point runs with `--verbose`
- **THEN** the line on standard error starts with `[provider=anthropic model=claude-opus-5-5 `

#### Scenario: Model override
- **WHEN** the entry point runs with `--model gpt-6.1-sol`
- **THEN** the request names the model `gpt-6.1-sol`

#### Scenario: Identity override
- **WHEN** the entry point runs with `--identity tests/fixtures/identity_b.md`
- **THEN** the system message holds that file's content
