# configuration Specification

## Purpose

Configuration keeps credentials and choices (model, identity, provider) outside the code and outside the repository, so they change without editing code and never get committed.

## Requirements

### Requirement: Settings outside the code
Credentials and the choice of model, identity and provider SHALL be read from the environment and from a `.env` file in the current directory, never from the code (R6). The settings are `OPENAI_API_KEY`, `IRIS_MODEL` (default `gpt-6-luna`), `IRIS_IDENTITY` (default `SOUL.md`) and `IRIS_PROVIDER` (default `openai`).

#### Scenario: Project starts from configuration (AC6)
- **GIVEN** a `.env` file with an API key and a model
- **WHEN** a question is asked
- **THEN** the provider is built with that key and that model

#### Scenario: Defaults apply when unset
- **WHEN** only the API key is configured
- **THEN** the model is `gpt-6-luna`, the identity `SOUL.md` and the provider `openai`

### Requirement: Precedence of settings
A command-line option SHALL override an environment variable, which SHALL override the `.env` file, which SHALL override the default; a variable set in the environment to a non-empty value SHALL NOT be overwritten by `.env`; an empty value, wherever it is set, SHALL count as unset.

#### Scenario: Environment wins over .env
- **GIVEN** `IRIS_MODEL` is set both in the environment and, differently, in `.env`
- **WHEN** the configuration is read
- **THEN** the environment's value is used

#### Scenario: Command line wins over environment
- **GIVEN** `IRIS_MODEL` is set in the environment
- **WHEN** a model is given on the command line
- **THEN** the command-line model is used

#### Scenario: Empty environment value counts as unset
- **GIVEN** `IRIS_MODEL` is set to an empty value in the environment and to `gpt-6-astra` in `.env`
- **WHEN** the configuration is read
- **THEN** the model is `gpt-6-astra`

### Requirement: .env format
The `.env` file SHALL be read as `KEY=VALUE` lines, ignoring blank lines and lines starting with `#`, and removing matching surrounding quotes from values; a missing `.env` SHALL not be an error.

#### Scenario: Comments, blanks and quotes
- **GIVEN** a `.env` with a comment line, a blank line and `IRIS_MODEL="gpt-6-astra"`
- **WHEN** the configuration is read
- **THEN** the model is `gpt-6-astra`

#### Scenario: No .env file
- **GIVEN** no `.env` file and the API key in the environment
- **WHEN** the configuration is read
- **THEN** it succeeds with the environment's key

### Requirement: Credentials never in the repository
The repository SHALL ignore `.env` and SHALL hold only a `.env.example` with placeholder values; no credential SHALL appear in versioned files (AC6).

#### Scenario: .env is ignored and the example has no real key (AC6)
- **WHEN** the repository's versioned files are checked
- **THEN** `.env` is git-ignored
- **AND** `.env.example` exists and holds only placeholder values

### Requirement: Missing API key
A missing API key SHALL fail with a clear message saying how to provide it, before any model call.

#### Scenario: No key anywhere
- **GIVEN** no API key in the environment nor in `.env`
- **WHEN** a question is asked
- **THEN** the error says to set `OPENAI_API_KEY` in the environment or in `.env`
- **AND** no model call is made
