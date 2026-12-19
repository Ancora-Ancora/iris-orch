# Spec Delta

## ADDED Requirements

### Requirement: Serve the page
`python -m iris.web` SHALL serve the page of one Conversation at `http://localhost:8700`, print that address once it can be opened, and stay up until interrupted. It SHALL NOT open a browser.

#### Scenario: Address printed
- **WHEN** the command starts with a valid configuration
- **THEN** standard output holds `http://localhost:8700` and the page answers there

### Requirement: Options of the page command
`iris.web` SHALL accept `--model`, `--identity`, `--verbose`, `--max-turns`, `--max-seconds`, `--max-tokens` and `--budget` as `iris.chat` does, and `--port`, a whole number from 1024 to 65535 given only on the command line. It SHALL have no option that approves and none that changes the address it listens on.

#### Scenario: Another port
- **WHEN** the command starts with `--port 8800`
- **THEN** the page answers at `http://localhost:8800` and that address is printed

#### Scenario: Limits from the command line
- **GIVEN** `--max-turns 1`
- **WHEN** a request from the page leads to a call
- **THEN** the Run stops at the turn limit

### Requirement: Errors at the start of the page command
A configuration or identity error, an invalid port and a port already in use SHALL print one `iris: ` line on standard error, with exit code 1 and no stack trace. Credentials found missing only at the first request SHALL NOT stop the server.

#### Scenario: Port in use
- **GIVEN** another program listening on port 8700
- **WHEN** the command starts
- **THEN** one `iris: ` line names the port and the exit code is 1

#### Scenario: Missing key
- **GIVEN** the provider is `openai` and no key is set
- **WHEN** the command starts
- **THEN** one `iris: ` line says how to provide the key, the exit code is 1 and nothing is served

#### Scenario: Invalid port
- **WHEN** the command starts with `--port 80` or `--port molti`
- **THEN** one `iris: ` line names the port and the exit code is 1

#### Scenario: Sign-in missing at the first request
- **GIVEN** the provider is `anthropic` with neither a key nor a sign-in
- **WHEN** the person sends a request from the page
- **THEN** the page shows the error and the server goes on answering

### Requirement: What the page command prints
`iris.web` SHALL print on standard error the warnings about the context as `iris.chat` does and, only with `--verbose`, provider, model and identity, the status of each call, the Stop reason and the measures after each Run. The text of requests and answers SHALL NOT be printed.

#### Scenario: Quiet by default
- **WHEN** a request that saves a note is pursued without options
- **THEN** nothing is printed about it until the server ends

#### Scenario: Verbose
- **WHEN** the same request is pursued with `--verbose`
- **THEN** standard error holds the call's status and the measures, and neither the request nor the answer

### Requirement: End of the page command
An interruption (Ctrl-C), also while a Run is in progress, SHALL end the server within a few seconds with exit code 0 after printing the effects of the open Conversation on the Mock store, as `iris.chat` does. No further request SHALL be sent to the model.

#### Scenario: Effects at the end of the page
- **GIVEN** a Conversation in which a note was saved
- **WHEN** the person presses Ctrl-C
- **THEN** the note is listed among the effects and the exit code is 0

#### Scenario: Interrupted while IRIS works
- **GIVEN** a Run waiting for a model that does not answer
- **WHEN** the person presses Ctrl-C
- **THEN** the command ends without waiting for the model and without a stack trace

### Requirement: Page demo without a key
`python -m iris.demo_pagina` SHALL serve the same page with a simulated model, without credentials nor network, and say at start that the model is simulated. Its answers SHALL let the person see a search saved in a note, a reminder, a message not sent, a stop at a limit, an unreachable model and a summary of older messages. It SHALL accept `--port`.

#### Scenario: Demo without credentials
- **GIVEN** no key and no network
- **WHEN** the demo runs and the person sends each request it suggests
- **THEN** each of those situations shows in the page
