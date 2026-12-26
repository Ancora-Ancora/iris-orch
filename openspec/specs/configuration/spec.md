# configuration Specification

## Purpose

Configuration keeps credentials and choices (model, identity, provider) outside the code and outside the repository, so they change without editing code and never get committed.

## Requirements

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

#### Scenario: No Claude credentials at all
- **GIVEN** the provider is `anthropic`, no `ANTHROPIC_API_KEY` is set and the vendor library finds no sign-in
- **WHEN** a question is asked
- **THEN** one line says to set `ANTHROPIC_API_KEY` in the environment or in `.env`, or to sign in with `ant auth login`
- **AND** no stack trace is printed and no answer is produced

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

### Requirement: Settings of compaction
Compaction SHALL be configured like the other settings, with the same precedence: `IRIS_COMPACT_THRESHOLD`, a number from 0 to 1 (default 0.8), the share of the Context budget above which the Conversation is compacted, 1 meaning never; and `IRIS_KEEP_RECENT`, a whole number from 0 up (default 6), the recent messages left identical. An invalid value SHALL be a configuration error naming the setting.

#### Scenario: Default compaction
- **WHEN** neither setting is configured
- **THEN** the share is 0.8 and the recent messages are 6

#### Scenario: Compaction from the environment
- **GIVEN** `IRIS_COMPACT_THRESHOLD=1` in the environment and `IRIS_KEEP_RECENT=0` in `.env`
- **WHEN** the configuration is read
- **THEN** the share is 1 and the recent messages are 0

#### Scenario: Invalid compaction setting
- **WHEN** `IRIS_COMPACT_THRESHOLD` is `1.5`, `-0.1`, `0,8` or `nan`, or `IRIS_KEEP_RECENT` is `-1` or `due`
- **THEN** reading the configuration fails with an error naming that setting

### Requirement: Where the memory is
`IRIS_DB` SHALL name the file of the memory, by default `data/iris.sqlite3` in the project, and `IRIS_USER` the Owner, by default `local`; both follow the precedence of the other settings. The folder SHALL be made when missing, and the default one SHALL be ignored by git. A file that cannot be opened, or is not one of IRIS, SHALL be a configuration error.

#### Scenario: Defaults of the memory
- **WHEN** neither is set
- **THEN** the file is `data/iris.sqlite3` in the project and the Owner `local`

#### Scenario: File that is not a memory
- **WHEN** `IRIS_DB` names a text file or a folder
- **THEN** the command prints one `iris: ` line that names it and exits 1, and the file is unchanged

### Requirement: Spending limits and prices
`IRIS_BUDGET_MAX_TOKENS` and `IRIS_BUDGET_MAX_COST` SHALL limit each Run, and `IRIS_PRICES` SHALL give the price of the models as `model=input/output`, separated by commas, in dollars per million tokens. All unset by default. A value that cannot be read SHALL be a configuration error that names the setting.

#### Scenario: Prices read
- **GIVEN** `IRIS_PRICES=gpt-6-luna=0.10/0.40,altro=1/2`
- **WHEN** the configuration is read
- **THEN** both models have their exact prices

#### Scenario: Value that cannot be read
- **WHEN** `IRIS_PRICES` is `gpt-6-luna=poco`, or `IRIS_BUDGET_MAX_COST` is `0` or `-1`
- **THEN** reading the configuration fails naming that setting

### Requirement: Settings of the knowledge
`IRIS_EMBEDDING_MODEL` (default `text-embedding-3-small`), `IRIS_RETRIEVAL_MIN_SCORE` (default 0.3, a number from -1 to 1), `IRIS_DOCS` (default `documenti/` in the project) and `IRIS_INDEX` (default `data/knowledge/`) SHALL be read like the other settings. A threshold that is not such a number SHALL stop the start with an error.

#### Scenario: Threshold not valid (AC10)
- **WHEN** `IRIS_RETRIEVAL_MIN_SCORE` is `2` or `molto`
- **THEN** the command ends with an error naming it, before any request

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

### Requirement: Folders of files and Readings
`IRIS_FILES` (default `data/files/` in the project), with a folder for each Owner, and `IRIS_READINGS` (default `data/readings/`) SHALL be read like the other settings. Both defaults SHALL be ignored by git.

#### Scenario: Folder chosen
- **GIVEN** `IRIS_FILES` set to another folder
- **WHEN** a file is attached
- **THEN** it is under that folder, in that of its Owner
