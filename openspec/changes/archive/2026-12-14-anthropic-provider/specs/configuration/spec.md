# Spec Delta

## ADDED Requirements

### Requirement: Claude credentials
For the Anthropic provider, `ANTHROPIC_API_KEY` SHALL be read from the environment or `.env` like the other settings and, when set, used for the call. When it is unset, the call SHALL use the sign-in the vendor library finds on its own (an `ant auth login` profile or `ANTHROPIC_AUTH_TOKEN` in the environment), so no key needs to be stored.

#### Scenario: Key from .env is used
- **GIVEN** the provider is `anthropic` and `.env` holds `ANTHROPIC_API_KEY`
- **WHEN** a question is asked
- **THEN** the Anthropic provider is built with that key

#### Scenario: Sign-in is used when no key is set
- **GIVEN** the provider is `anthropic` and no `ANTHROPIC_API_KEY` in the environment nor in `.env`
- **WHEN** a question is asked
- **THEN** the Anthropic provider is built without a key, leaving the credentials to the vendor library's sign-in
- **AND** no error is raised before the call

## MODIFIED Requirements

### Requirement: Settings outside the code
Credentials and the choice of model, identity and provider SHALL be read from the environment and from a `.env` file in the current directory, never from the code (R6). The settings are `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `IRIS_MODEL` (default per provider: `gpt-6-luna` for `openai`, `claude-opus-5-5` for `anthropic`), `IRIS_IDENTITY` (default `SOUL.md`) and `IRIS_PROVIDER` (default `openai`).

#### Scenario: Project starts from configuration (AC6)
- **GIVEN** a `.env` file with an API key and a model
- **WHEN** a question is asked
- **THEN** the provider is built with that key and that model

#### Scenario: Defaults apply when unset
- **WHEN** only the API key is configured
- **THEN** the model is `gpt-6-luna`, the identity `SOUL.md` and the provider `openai`

#### Scenario: Claude default model
- **WHEN** the provider is `anthropic` and no model is configured
- **THEN** the model is `claude-opus-5-5`

#### Scenario: Configured model wins over the provider default
- **GIVEN** the provider is `anthropic`
- **WHEN** `IRIS_MODEL` is `claude-sonnet-5-5`
- **THEN** the model is `claude-sonnet-5-5`

### Requirement: Missing API key
A missing API key SHALL fail with a clear message saying how to provide it, before any model call.

#### Scenario: No key anywhere
- **GIVEN** no API key in the environment nor in `.env`
- **WHEN** a question is asked
- **THEN** the error says to set `OPENAI_API_KEY` in the environment or in `.env`
- **AND** no model call is made

#### Scenario: No Claude credentials at all
- **GIVEN** the provider is `anthropic`, no `ANTHROPIC_API_KEY` is set and the vendor library finds no sign-in
- **WHEN** a question is asked
- **THEN** one line says to set `ANTHROPIC_API_KEY` in the environment or in `.env`, or to sign in with `ant auth login`
- **AND** no stack trace is printed and no answer is produced
