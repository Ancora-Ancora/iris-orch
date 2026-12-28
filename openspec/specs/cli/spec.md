# cli Specification

## Purpose

The command line is IRIS's minimal entry point: it asks the model one question, with the configured identity, and prints the answer, with no orchestration in between.

## Requirements

### Requirement: Ask one question from the command line
`python -m iris.llm_hello "<question>"` SHALL send the identity and the question to the model in one request and print the answer's content on standard output as returned, with no intermediate processing (R1).

#### Scenario: Answer printed (AC1)
- **GIVEN** a configured provider that answers "Ciao"
- **WHEN** `python -m iris.llm_hello "Chi sei?"` runs
- **THEN** standard output is the answer's content
- **AND** exactly one request was sent, holding the identity as system message and the question as user message
- **AND** the exit code is 0

#### Scenario: Live answer (AC1)
- **GIVEN** real credentials for a provider
- **WHEN** a question is asked in a live run through that provider
- **THEN** a non-empty answer is printed
- **AND** the run's provider, model and outcome are recorded

#### Scenario: Live runs per provider
- **GIVEN** credentials for one provider and none for the other
- **WHEN** the live runs are started
- **THEN** they run for the provider with credentials
- **AND** they are skipped, not failed, for the provider without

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

### Requirement: Non-stop finish is not an error
An answer whose finish reason is not `stop` SHALL still be printed with exit code 0; the finish reason is visible with `--verbose`.

#### Scenario: Truncated answer
- **GIVEN** a provider answering with finish reason `length`
- **WHEN** the entry point runs with `--verbose`
- **THEN** the partial answer is printed
- **AND** the verbose line shows `finish=length`
- **AND** the exit code is 0

### Requirement: Errors without stack traces
A missing question SHALL be a usage error with exit code 2; a configuration, identity or provider error SHALL print one line on standard error with exit code 1, without a stack trace.

#### Scenario: Missing question
- **WHEN** the entry point runs with no question
- **THEN** a usage message is printed and the exit code is 2

#### Scenario: Provider failure
- **GIVEN** the provider fails the call
- **WHEN** the entry point runs
- **THEN** standard error holds one line describing the error, with no stack trace
- **AND** the exit code is 1

### Requirement: Ask for a structured answer
`python -m iris.structured_hello "<question>"` SHALL ask the model through the configured provider for an agent's answer (a message, its Proposed actions, whether approval is needed) and print the validated value on standard output as one JSON object and nothing else.

#### Scenario: Structured answer printed
- **GIVEN** a configured provider that answers with a conforming agent's answer
- **WHEN** `python -m iris.structured_hello "Ricordami di chiamare Marta domani alle 10"` runs
- **THEN** standard output is one JSON object with `message`, `actions` and `needs_approval`, accented letters intact
- **AND** the exit code is 0

#### Scenario: Corrected answer printed
- **GIVEN** a provider that answers first with malformed output, then with a conforming answer
- **WHEN** the command runs
- **THEN** standard output holds only the conforming answer
- **AND** the exit code is 0

### Requirement: Context of a structured question
The request SHALL hold one system message with the identity, the instructions for the answer's shape and the current local date and time with its UTC offset and weekday, followed by the question as user message.

#### Scenario: System message content
- **GIVEN** the current time is Tuesday 2026-12-15 22:00 at offset +01:00
- **WHEN** the command runs
- **THEN** the system message starts with the identity file's content
- **AND** it names the fields of the answer
- **AND** it holds `2026-12-15T22:00:00+01:00` and `Tuesday`

### Requirement: Options of the structured command
The command SHALL accept `--model` and `--identity` as `llm_hello` does, `--max-attempts` for the total number of attempts (2 by default), and `--verbose` to print on standard error the provider, model and identity, then the log line of each attempt.

#### Scenario: Attempts limit from the command line
- **GIVEN** a provider that always answers with malformed output
- **WHEN** the command runs with `--max-attempts 3`
- **THEN** exactly three requests are sent

#### Scenario: Invalid attempts limit
- **WHEN** the command runs with `--max-attempts 0` or a value that is not a number
- **THEN** a usage message is printed and the exit code is 2
- **AND** no request is sent

#### Scenario: Verbose structured command
- **GIVEN** a provider that answers first with malformed output, then with a conforming answer
- **WHEN** the command runs with `--verbose`
- **THEN** standard error holds one line with provider, model and identity, then one line per attempt
- **AND** standard output holds only the JSON object

#### Scenario: Quiet by default
- **WHEN** the command succeeds without `--verbose`
- **THEN** standard error is empty

### Requirement: Failure of the structured command
When no valid answer is obtained within the limit, the command SHALL print one line on standard error with the number of attempts, the last error and the tokens spent, plus the last answer's finish reason when it is not `stop` (a truncated or refused answer), print nothing on standard output and exit with code 1. Other errors SHALL behave as for `llm_hello`.

#### Scenario: Attempts exhausted
- **GIVEN** a provider that always answers with malformed output
- **WHEN** the command runs
- **THEN** standard output is empty
- **AND** standard error is one `iris: ` line with the attempts, the last error and the token totals
- **AND** when the last answer was truncated or refused, that line names its finish reason
- **AND** the exit code is 1

#### Scenario: Configuration or provider error
- **WHEN** the provider fails, or the configuration or the identity is invalid
- **THEN** one `iris: ` line is printed on standard error, without a stack trace
- **AND** the exit code is 1

### Requirement: Ask with tools
`python -m iris.tools_hello "<request>"` SHALL run one Turn through the configured provider with IRIS's Tools on a new Mock store, and print only the answer on standard output.

#### Scenario: Reminder asked for
- **GIVEN** a provider that asks for a reminder and then answers
- **WHEN** the command runs
- **THEN** standard output holds only the answer
- **AND** the exit code is 0

#### Scenario: Message denied
- **GIVEN** a provider that asks for a message and then answers
- **WHEN** the command runs and the person answers `n`
- **THEN** the answer is printed, the effects hold no message and the exit code is 0

### Requirement: Context of a request with tools
The request SHALL hold one system message with the identity and the current local date and time with its UTC offset and weekday, followed by the request as user message.

#### Scenario: System message of a request with tools
- **GIVEN** the current time is Thursday 2026-12-17 22:00 at offset +01:00
- **WHEN** the command runs
- **THEN** the system message starts with the identity file's content
- **AND** it holds `2026-12-17T22:00:00+01:00` and `Thursday`

### Requirement: Effects always shown
After the Turn, the command SHALL print on standard error what the run added to the Mock store (notes, reminders, messages), or that there were no effects, and that these effects are simulated and not kept. It SHALL do so also when the Turn fails. The answer SHALL NOT be able to hide or change these lines: its control characters other than line feed and tab, and its other refused invisible characters, SHALL be printed as spaces.

#### Scenario: Effects of a run
- **WHEN** a run saves a note and sends an approved message
- **THEN** standard error lists both, with the message's recipient, and says they are simulated and not kept

#### Scenario: Read-only run
- **WHEN** a run only searches
- **THEN** standard error says that there were no effects

#### Scenario: Failure after an action
- **GIVEN** a message approved and sent, and a provider that fails at the second request
- **WHEN** the command runs
- **THEN** standard error lists the message and holds one `iris: ` line with the failure
- **AND** standard output is empty and the exit code is 1

#### Scenario: Answer with control characters
- **GIVEN** a run that saved a note and an answer holding terminal codes that move the cursor up and clear the screen
- **WHEN** the command prints the answer
- **THEN** the codes are printed without their control characters and the lines of the effects stay

### Requirement: Options of the command with tools
The command SHALL accept `--model` and `--identity` as `llm_hello` does, `--nega` to deny every critical call without asking, and `--verbose` to print on standard error the provider, model and identity, then one line per call. It SHALL have no option that approves.

#### Scenario: Deny without asking
- **GIVEN** a provider that asks for a message
- **WHEN** the command runs with `--nega`
- **THEN** nobody is asked and no message is sent
- **AND** the exit code is 0

#### Scenario: Verbose command with tools
- **WHEN** the command runs with `--verbose` and the model asks for one Tool
- **THEN** standard error holds a line with provider, model and identity and a line naming the Tool and its result
- **AND** standard output holds only the answer

### Requirement: Errors of the command with tools
A missing request SHALL be a usage error with exit code 2. A configuration, identity or provider error SHALL print one `iris: ` line on standard error with exit code 1, without a stack trace.

#### Scenario: Missing request
- **WHEN** the command runs with no request
- **THEN** a usage message is printed and the exit code is 2

#### Scenario: Provider failure at the first request
- **WHEN** the provider fails at the first request
- **THEN** one `iris: ` line is printed on standard error and the exit code is 1

### Requirement: Tools demo without a key
`python -m iris.demo_strumenti` SHALL show a Turn with a simulated model, without network or credentials: by default a denied message, with `approva` an approved one, with `lettura` a search, with `errore` a Tool error, with `segnaposto` the placeholder `recall`, with `chiedi` a message for which the person at the terminal is really asked. Except for `chiedi`, the answer to the question is simulated and shown.

#### Scenario: Denied message shown
- **WHEN** the command runs with no argument
- **THEN** it shows the five Tools offered at the first request and none at the second, the outcome `DENIED` and 0 messages sent
- **AND** the exit code is 0

#### Scenario: Approved message shown
- **WHEN** the command runs with `approva`
- **THEN** it shows the question and 1 message sent

#### Scenario: Read-only tool shown
- **WHEN** the command runs with `lettura`
- **THEN** it shows the search's outcome and no question

#### Scenario: Error and placeholder shown
- **WHEN** the command runs with `errore` or `segnaposto`
- **THEN** it shows respectively the error of a reminder due `domani` and the empty result of `recall`

#### Scenario: Question to the person
- **GIVEN** a terminal
- **WHEN** the command runs with `chiedi` and the person answers `s`
- **THEN** it shows 1 message sent, and 0 with any other answer

### Requirement: Pursue a request
`python -m iris.agent_hello "<request>"` SHALL run one Run through the configured provider with IRIS's Tools on a new Mock store, its identity, the configured Context policy and the current local date and time at the start of the person's message, and print only the final answer on standard output.

#### Scenario: Task completed
- **GIVEN** a provider that asks for a search, then for a note, then answers
- **WHEN** the command runs
- **THEN** standard output holds only the final answer
- **AND** the exit code is 0

#### Scenario: Context over budget
- **GIVEN** `IRIS_CONTEXT_MAX_TOKENS` set to 10
- **WHEN** the command runs
- **THEN** no request is sent, the program's final answer and `stop: error` with the tokens needed and the budget are printed and the exit code is 1

### Requirement: Progress of a run
While the Run goes on, the command SHALL print on standard error one line per Turn as it ends, naming its number and each call with its outcome (`turn 2: save_note done`) or `answer` when it had no call; then `stop: <stop reason>`, with the stop detail when there is one; then the effects on the Mock store as `tools_hello` does, also when the Run fails.

#### Scenario: Lines of a run
- **GIVEN** a provider that asks for a search, then for a note, then answers
- **WHEN** the command runs
- **THEN** standard error holds `turn 1: search_web done`, `turn 2: save_note done`, `turn 3: answer` and `stop: completed`, in this order
- **AND** it lists the note among the effects

### Requirement: Exit code of a run
The command SHALL exit with 0 when the Run stops as completed, max turns, max time, max cost or denied, and with 1 when it stops as error, after printing the final answer and the lines of the Run. A configuration or identity error SHALL print one `iris: ` line with exit code 1 and start no Run; a missing request SHALL be a usage error with exit code 2.

#### Scenario: Run stopped by a limit
- **WHEN** the Run stops as max turns
- **THEN** the program's final answer is printed and the exit code is 0

#### Scenario: Run ended by a provider failure
- **WHEN** the provider fails at the second request
- **THEN** the final answer and `stop: error` with the failure are printed and the exit code is 1

#### Scenario: Invalid limit on the command line
- **WHEN** the command runs with `--max-turns 0`
- **THEN** one `iris: ` line is printed, no request is sent and the exit code is 1

### Requirement: Options of the run command
The command SHALL accept `--model`, `--identity`, `--nega` and `--verbose` as `tools_hello` does (with `--verbose` also printing the `run_id`), `--max-turns`, `--max-seconds` and `--max-tokens` over the limit settings, and `--trace` to print on standard error the whole Run as JSON. It SHALL have no option that approves.

#### Scenario: Trace of the run
- **WHEN** the command runs with `--trace`
- **THEN** standard error holds a JSON object with the `run_id`, the Turns with their calls and outcomes, the Stop reason, the usage and the start and end times
- **AND** standard output holds only the final answer

#### Scenario: Turn limit from the command line
- **GIVEN** a provider that always asks for a search
- **WHEN** the command runs with `--max-turns 2`
- **THEN** two searches run and standard error holds `stop: max_turns`

#### Scenario: Deny without asking in a run
- **GIVEN** a provider that asks for a message
- **WHEN** the command runs with `--nega`
- **THEN** nobody is asked, no message is sent and standard error holds `stop: denied`

### Requirement: Loop demo without a key
`python -m iris.demo_ciclo` SHALL show a Run with a scripted model, without network or credentials, printing each request, each Turn and the Stop reason: by default a task of two steps; `limite` a model that never stops asking (turn limit 3); `diniego` a denied message; `errore` a provider failure; `tempo` a simulated clock past the time limit; `costo` a simulated usage past the token limit; `chiedi` a message for which the person at the terminal is really asked.

#### Scenario: Two-step task shown
- **WHEN** the command runs with no argument
- **THEN** it shows a search, then a note, 3 Turns and `completed`
- **AND** the exit code is 0

#### Scenario: Each stop reason shown
- **WHEN** the command runs with `limite`, `diniego`, `errore`, `tempo` or `costo`
- **THEN** it shows respectively `max_turns` after 3 Turns, `denied`, `error`, `max_time` and `max_cost`, each with the final answer

#### Scenario: Question to the person in the loop demo
- **GIVEN** a terminal
- **WHEN** the command runs with `chiedi` and the person answers `s`
- **THEN** it shows 1 message sent and `completed`, and with any other answer 0 messages and `denied`

### Requirement: Measures of the context in a run
With `--verbose`, `agent_hello` SHALL print on standard error one line per request with its estimated tokens and the prefix reused, and after the Run one line with the number of requests, the peak, the total, the compactions, the Restarts and the tokens of the summaries. With `--trace`, the JSON object SHALL hold the same measures under a key of their own, beside the Run's fields, which do not change. Without these options no measure is printed.

#### Scenario: Verbose measures
- **GIVEN** a Run of three requests
- **WHEN** the command runs with `--verbose`
- **THEN** standard error holds three lines with tokens and prefix reused and one with requests, peak, total, compactions, Restarts and tokens of the summaries

#### Scenario: Measures in the trace
- **WHEN** the command runs with `--trace`
- **THEN** the JSON object holds the Run's fields as before and a `context` key with each request's tokens and prefix reused, the peak, the total, the compactions, the Restarts and the tokens of the summaries

#### Scenario: No measures by default
- **WHEN** the command runs without `--verbose` and `--trace`
- **THEN** no measure of the Context is printed

### Requirement: Context demo without a key
`python -m iris.demo_contesto` SHALL show the Context at work with a scripted model, without network or credentials: by default the sample Conversation of 30 exchanges with compaction off and on; `archivio` a huge report, its Excerpt, and the portion the model then reads to answer; `ripartenza` a Restart; `budget` a Context that does not fit. An unknown scenario SHALL be a usage error with exit code 2.

#### Scenario: Compaction compared
- **WHEN** the command runs with no argument
- **THEN** it shows for each configuration the total, the peak, the prefix reused, the compactions, the tokens of the summaries and how many of the three facts the last answer reports
- **AND** at least one configuration loses a fact, which the Archive still holds

#### Scenario: Archive shown
- **WHEN** the command runs with `archivio`
- **THEN** it shows the Excerpt with its reference and size, a `read_archive` call whose result holds the detail asked for, the size of each request and `completed`
- **AND** the exit code is 0

#### Scenario: Restart shown
- **WHEN** the command runs with `ripartenza`
- **THEN** it shows the Handoff, with the calls done and what is left marked as an estimate, the number of Restarts, a peak within the budget and `completed`

#### Scenario: Budget error shown
- **WHEN** the command runs with `budget`
- **THEN** it shows `error` with the tokens needed and the budget, and 0 requests sent to the model

### Requirement: Chat with IRIS
`python -m iris.chat` SHALL hold one Conversation at the terminal: each line the person writes is a request pursued by its own Run, with its own limits and its own date, on the kept store and the memory of the Owner, and one Archive. Only the answers go to standard output; the lines of each Turn, and the Stop reason when it is not completed, go to standard error. A blank line is ignored, and a Run that stops as error does not end the chat.

#### Scenario: Second request builds on the first
- **GIVEN** a chat in which the person gives a fact and then asks for it
- **WHEN** the second request is sent to the model
- **THEN** its Context holds the first request and its answer

#### Scenario: Chat goes on after an error
- **GIVEN** a provider that fails at the first request and answers the second
- **WHEN** the person writes two messages
- **THEN** standard error holds `stop: error` for the first and the second answer is printed

#### Scenario: Input that is not a terminal
- **GIVEN** two messages piped to the command, the first of which leads to a critical call
- **WHEN** the chat runs
- **THEN** both are pursued, the critical call is denied without reading an answer from the pipe, and no prompt is printed

### Requirement: Marks and commands of the chat
A line that starts with `!` SHALL be sent without it and its message SHALL be Protected for the whole Conversation; the chat confirms it. `/context` SHALL show the measures of the Conversation, `/memory` the Profile and the latest 10 Memories, `/save` and `/saved` SHALL act on saved Conversations, and `/exit` SHALL end it. Any other line made only of `/` and one word SHALL be reported as an unknown command and not sent.

#### Scenario: Protected message
- **WHEN** the person writes `!Rispondi sempre con una frase.`
- **THEN** the model receives `Rispondi sempre con una frase.` and the message survives a later compaction identical

#### Scenario: Measures on request
- **WHEN** the person writes `/context` after two answers
- **THEN** requests, peak, total, compactions, Restarts and the tokens of the summaries are shown, and no request is sent

#### Scenario: Unknown command
- **WHEN** the person writes `/aiuto`
- **THEN** a line says that the command is unknown, names the known ones, and no request is sent

#### Scenario: Memory on request
- **WHEN** the person writes `/memory`
- **THEN** the Profile and the latest Memories are shown with their dates, and no request is sent

### Requirement: End of the chat
`/exit`, the end of the input or an interruption (Ctrl-C), also while a Run is in progress, SHALL end the chat with exit code 0 after printing the effects of the whole Conversation on the Mock store, as `agent_hello` does. A configuration or identity error SHALL print one `iris: ` line with exit code 1. Ctrl-C at the approval question stays a denial and does not end the chat.

#### Scenario: Effects at the end
- **GIVEN** a chat in which a note was saved at the first request
- **WHEN** the person writes `/exit` after the third
- **THEN** the note is listed among the effects and the exit code is 0

#### Scenario: Interrupted while working
- **GIVEN** a Run that saved a note and is waiting for the model
- **WHEN** the person presses Ctrl-C
- **THEN** the chat ends without a stack trace and the note is listed among the effects

#### Scenario: Interrupted at the approval question
- **GIVEN** a critical call waiting for the person's answer
- **WHEN** the person presses Ctrl-C
- **THEN** the call is denied, nothing is sent and the chat goes on

### Requirement: Options of the chat
The chat SHALL accept `--model`, `--identity`, `--nega`, `--verbose`, `--max-turns`, `--max-seconds` and `--max-tokens` as `agent_hello` does, `--budget` over `IRIS_CONTEXT_MAX_TOKENS`, and `--resume` with the name of a saved Conversation. With `--verbose` it SHALL print the measures after every answer. It SHALL have no option that approves.

#### Scenario: Tight budget
- **GIVEN** a scripted provider and `--budget 2400`
- **WHEN** the person writes enough messages to pass the share
- **THEN** a compaction happens and every request stays within 2400 tokens

#### Scenario: Measures after every answer
- **WHEN** the chat runs with `--verbose`
- **THEN** each answer is followed on standard error by the measures so far, and without it they appear only with `/context`

### Requirement: Budget that cannot be met in the chat
When a Run of the chat stops because its Context does not fit, the chat SHALL add to the answer a line on standard error that suggests a shorter message or a new chat.

#### Scenario: Too much protected content
- **GIVEN** Protected messages larger than the budget
- **WHEN** the person writes another message
- **THEN** no request is sent, the program's answer is printed and standard error suggests a shorter message or a new chat

### Requirement: Warnings about the context
`agent_hello` and `iris.chat` SHALL print on standard error, whatever the options, one line for each failed archiving or summary and one for each Restart, which says that details may now be only in the Archive. Successful compactions SHALL be printed only with `--verbose`.

#### Scenario: Restart shown without options
- **GIVEN** a Run that restarts
- **WHEN** `agent_hello` runs without options
- **THEN** standard error holds one line about the Restart with the Archive's reference, and none about compactions or measures

#### Scenario: Failed summary shown
- **GIVEN** a provider that fails at the summary request
- **WHEN** `agent_hello` runs without options
- **THEN** standard error holds one line saying that the Conversation was not summarised

### Requirement: Budget and threshold too close
When the result threshold is above half the Context budget, `agent_hello` and `iris.chat` SHALL print at start one warning line naming both settings and their values, and run anyway.

#### Scenario: Threshold above half the budget
- **GIVEN** a Context budget of 2400 and the default threshold of 2000
- **WHEN** the command runs
- **THEN** one line on standard error names `IRIS_CONTEXT_MAX_TOKENS` and `IRIS_MAX_TOOL_RESULT_TOKENS` with their values, and the Run starts

#### Scenario: Default values
- **WHEN** the command runs with the default limits
- **THEN** no such line is printed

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
An interruption (Ctrl-C), also while a Run is in progress, SHALL end the server within a few seconds with exit code 0 after printing the effects of all its Conversations, as `iris.chat` does. No further request SHALL be sent to the model.

#### Scenario: Effects at the end of the page
- **GIVEN** a Conversation in which a note was saved
- **WHEN** the person presses Ctrl-C
- **THEN** the note is listed among the effects and the exit code is 0

#### Scenario: Interrupted while IRIS works
- **GIVEN** a Run waiting for a model that does not answer
- **WHEN** the person presses Ctrl-C
- **THEN** the command ends without waiting for the model and without a stack trace

#### Scenario: Effects of an earlier Conversation
- **GIVEN** a note saved before a new Conversation was started from the page
- **WHEN** the person presses Ctrl-C
- **THEN** the note is listed among the effects

### Requirement: Page demo without a key
`python -m iris.demo_pagina` SHALL serve the same page with a simulated model, without credentials nor network, and say at start that the model is simulated. Its answers SHALL let the person see a search saved in a note, a reminder, a message asked and then sent or not according to the decision, a note and a message in the same Turn, a stop at a limit, an unreachable model, a Created document and a summary of older messages. It SHALL accept `--port`.

#### Scenario: Demo without credentials
- **GIVEN** no key and no network
- **WHEN** the demo runs and the person sends each request it suggests
- **THEN** each of those situations shows in the page

#### Scenario: Demo answer follows the decision
- **GIVEN** the demo's request to write to Marta
- **WHEN** the person chooses `Non inviare`
- **THEN** the simulated answer says that the message was not sent because the person chose so

### Requirement: Commands that keep
`iris.chat`, `iris.web` and `iris.agent_hello` SHALL use the memory and the kept store of the Owner. Their effects SHALL list also what was written in the memory, and say that actions are simulated and that what is listed is kept on this computer; the other commands SHALL keep saying that nothing is kept.

#### Scenario: Two programs (AC1, AC9)
- **GIVEN** `agent_hello` run with a request that leads the model to change the Profile
- **WHEN** it is run again, as another program, with another request
- **THEN** the first request to the model holds the Profile

#### Scenario: Effects that are kept
- **WHEN** a run changes the Profile, writes a Memory and saves a note
- **THEN** standard error lists the three and says that they are kept on this computer

### Requirement: Memory demo without a key
`python -m iris.demo_memoria` SHALL show the memory with a simulated model, without credentials nor network, on a new file whose path it prints: by default three Conversations (what is written, the Profile already there, a Memory found with `recall`), with `selettiva` what a limit saves over 40 Memories, with `utenti` two Owners who do not see each other, with `ripresa` a Conversation saved and taken up again. An unknown scenario SHALL exit with code 2.

#### Scenario: Three Conversations
- **WHEN** the demo runs
- **THEN** the second Conversation uses the Profile with no Tool, the third calls `recall`, and the file printed can be read with a SQLite client

#### Scenario: Two Owners in the demo
- **WHEN** the demo runs with `utenti`
- **THEN** it shows that B finds nothing of A's and that A's Profile is refused to B

#### Scenario: Resume in the demo
- **WHEN** the demo runs with `ripresa`
- **THEN** it shows, after a restart, the messages and the archived text read again, and a new Conversation that has neither

### Requirement: Save and resume in the chat
`/save <name>` SHALL save the Conversation under a name of at most 80 visible characters, and `/save` alone under the name it already has. A name already used by another Conversation SHALL be refused. The chat SHALL save only when asked. `/saved` SHALL list the saved Conversations, the latest first. `--resume <name>` SHALL take one up again; an unknown name SHALL be an error with exit code 1 before any request.

#### Scenario: Saved and resumed by another program (AC8)
- **GIVEN** a chat in which the person told a code and wrote `/save cena`
- **WHEN** another chat starts with `--resume cena` and a request is sent
- **THEN** the request holds the messages of the first chat

#### Scenario: Not asked, not saved
- **WHEN** a chat ends without `/save`
- **THEN** `/saved` in another chat does not list it

#### Scenario: Name of another Conversation
- **GIVEN** a Conversation saved as `cena`
- **WHEN** another one is saved with `/save cena`
- **THEN** a line refuses it and the first is unchanged

#### Scenario: Unknown name to resume
- **WHEN** the chat starts with `--resume niente`
- **THEN** one `iris: ` line says that it is not saved, the exit code is 1 and no request is sent

#### Scenario: Nothing to save under
- **WHEN** the person writes `/save` in a Conversation never saved
- **THEN** a line asks for a name and nothing is saved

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

### Requirement: Suite command
`python -m iris.runtime.verification` SHALL run the cases of `evals/` with the simulated model, without network or credentials, print one line for each and one of totals, and write the report. `--dir` takes the cases from another folder; `--live` uses the configured model; `--trace` with the start of an identifier prints a Run of the reports. It SHALL exit with 1 when a case fails or cannot be read.

#### Scenario: Without network (AC1, AC8)
- **WHEN** it runs with no key
- **THEN** all cases pass and it prints outcomes, tokens and duration

#### Scenario: Broken case
- **GIVEN** `--dir` with a case that expects a wrong time
- **THEN** it prints the expectation not met in full and exits with 1

#### Scenario: Live (AC8)
- **WHEN** `--live` is given
- **THEN** the configured model is asked and the report names model and versions

### Requirement: Verification of a request
`iris.agent_hello --verify` SHALL ask the model for the completion marker and, after the Run, print on standard error the outcome of its verification and each failure. Answer and exit code SHALL NOT change.

#### Scenario: Declared but not done
- **GIVEN** a model that declares completion after a failed call
- **THEN** standard error says that the verification failed naming the Tool, and the answer has no marker

### Requirement: Verification demos without a key
`iris.demo_verifica percorso` SHALL show a right answer with a wrong path; `completamento` SHALL show a failed call declared done, a failed check with the judge never asked, and the same Run without marker, with a criterion failed and with all passed.

#### Scenario: Demos (AC2, AC9, AC12, AC13)
- **WHEN** they run without network
- **THEN** they show score 0.50, and the three outcomes with the number of requests to the judge

### Requirement: Index command
`iris.rag.ingest` SHALL make the index hold the documents of the folder, removing those no longer there, and print files, segments and errors; with paths, only those SHALL be indexed. It SHALL say that the texts are sent to the embedding service, and how many pages are to be sent to the model, before sending any; with more than 50, or than `--max-pages`, it SHALL send nothing. It SHALL exit 1 when a file failed.

#### Scenario: Document taken away
- **GIVEN** a folder indexed and then a file removed
- **WHEN** the command runs again
- **THEN** its segments are no longer in the index

#### Scenario: Pages to look at
- **GIVEN** a folder with a scan of 3 pages never read
- **WHEN** the command runs
- **THEN** it says that 3 pages are sent to the model, before the first is

#### Scenario: Too many pages
- **GIVEN** a folder with 60 pages to look at
- **WHEN** the command runs without `--max-pages`
- **THEN** nothing is sent, the index stays as it was, and the error names the option

### Requirement: Knowledge demo without a key
`iris.demo_conoscenza` SHALL show, with a simulated model and simulated embeddings, an answer with a citation that holds, a question without an answer in the documents, and two versions of a document, with and without a date limit.

#### Scenario: Without network
- **WHEN** the demo runs with no credentials and no network
- **THEN** it ends with exit 0

### Requirement: Pages of the web at the terminal
`iris.chat` and `iris.agent_hello` SHALL print on standard error, after an answer, title and address of each page that the real searches of that request found, each once.

#### Scenario: Real search at the terminal
- **GIVEN** a request whose real search found two pages
- **WHEN** the answer is printed
- **THEN** standard error holds a line for each, with its address

### Requirement: Attaching from the terminal
`iris.agent_hello` SHALL attach the files given with `--allegato`, one for each use of the option. In `iris.chat` `/attach FILE` SHALL attach a file to the next request and say so on standard error. A file that cannot be attached SHALL be an error before any request.

#### Scenario: Photo with a request
- **WHEN** `iris.agent_hello --allegato appunti.png "Salva le attività"` runs
- **THEN** the first request to the model holds the image and its name

#### Scenario: Attached in the chat
- **WHEN** the person writes `/attach appunti.png` and then a request
- **THEN** that request holds the image and the one after adds none

#### Scenario: File missing
- **WHEN** the file does not exist
- **THEN** `agent_hello` exits 1 with no stack trace, and the chat goes on

### Requirement: Reading demo without a key
`iris.demo_multimodale` SHALL show, with a simulated model, both Readings of the same table, the Reading chosen for each fixture with its rule, and its cost.

#### Scenario: Without network
- **WHEN** the demo runs with no credentials and no network
- **THEN** it ends with exit 0

### Requirement: Created documents at the terminal
`iris.agent_hello`, `iris.chat` and `iris.web` SHALL list on standard error, with the effects at their end, each Created document with its full path, apart from the simulated effects and said to be real files. They SHALL NOT say that there were no effects when one was created, also when the Run fails or is interrupted. `iris.chat` SHALL also say it as soon as the document is there.

#### Scenario: Document of a run
- **GIVEN** a scripted model that creates `riepilogo.pdf` and answers
- **WHEN** `iris.agent_hello` runs
- **THEN** standard error holds the full path of the file, not among the simulated effects, and does not say that there were no effects
- **AND** standard output holds only the answer

#### Scenario: Document refused
- **WHEN** the only call to `crea_documento` fails
- **THEN** no document is listed and the Turn's line says `crea_documento failed`

#### Scenario: Document created from the page
- **GIVEN** a document created in the page, and then a new Conversation
- **WHEN** the person presses Ctrl-C
- **THEN** its full path is listed

### Requirement: Workspace and documents demos without a key
`iris.demo_multimodale` SHALL accept `cartella`, which tries five paths on a Workspace of its own, one allowed and four refused with the reason, and `documenti`, which creates a PDF and a DOCX and then is refused the same name. Without an argument it SHALL do what it did. Neither SHALL need a key or the network, nor touch the files of the Owner.

#### Scenario: Five paths
- **WHEN** `cartella` runs
- **THEN** only `riepilogo.pdf` is allowed, the refused ones include a link with a harmless name, and the exit code is 0

#### Scenario: Two documents and a refusal
- **WHEN** `documenti` runs
- **THEN** it shows the text of the PDF and of the DOCX created, then the error for the same name, and the exit code is 0

#### Scenario: No argument
- **WHEN** the demo runs without an argument
- **THEN** its output is that of the Readings, as before

### Requirement: Comparison command
`iris.rag.compare_chunking FOLDER --questions FILE` SHALL compare `fixed` 800/100, `recursive` 800/100, `table` 800/100 and `table` 1200/100, or in their place those given with `--policy strategy:size:overlap`, at least two. It SHALL print the numbers of each and a line for each question. It SHALL exit 1 when a document, the questions or a Run failed.

#### Scenario: Chunkings of one's own
- **WHEN** it runs with `--policy recursive:300:50 --policy table:300:0`
- **THEN** only those two are compared

#### Scenario: Chunking not valid
- **WHEN** `--policy table:300` or `--policy other:300:0` is given
- **THEN** it ends with an error that names the option, before anything is read

### Requirement: Comparison without a key
Without `--live` the comparison SHALL need neither key nor network: simulated embeddings, the pages transcribed in the file of `--transcriptions`, and a simulated model that quotes the row of the value when a Segment found holds it. It SHALL say that it is simulated and decides nothing. A page to be looked at that the file does not have SHALL be an error.

#### Scenario: Simulated
- **WHEN** it runs on the corpus of the project without credentials and network
- **THEN** it prints the numbers, says that they are simulated, and exits 0

#### Scenario: Page not transcribed
- **WHEN** a page to be looked at is missing from the file
- **THEN** the error names document and page

### Requirement: Live comparison
With `--live` the comparison SHALL use the configured model and embeddings and the kept Readings. Before sending anything it SHALL say how many pages, Runs and texts leave the computer. At the end it SHALL name the file with its Runs.

#### Scenario: Told before
- **GIVEN** a folder with 5 pages never read, 10 questions and 4 chunkings
- **WHEN** it runs with `--live`
- **THEN** it says 5 pages and 40 Runs before the first request

#### Scenario: No key
- **WHEN** it runs with `--live` and without credentials
- **THEN** it exits 1 with no stack trace, and nothing is sent

### Requirement: Citations demo without a key
`iris.demo_multimodale citazioni` SHALL show, without key or network, four Citations of a value of a table, three of the right document and one that supports it, each with the reason.

#### Scenario: One in four
- **WHEN** it runs
- **THEN** only the Citation with row, column and value is said to support, the others say what is missing, and the exit code is 0

### Requirement: Headings beside a source at the terminal
Where the Citations of an answer are printed, one whose extract has headings that were not quoted SHALL be followed by them, after its words.

#### Scenario: Row of a table
- **GIVEN** an answer that quotes a row of a table without its headings
- **WHEN** its sources are printed
- **THEN** the line has the words quoted and then the headings of the columns

#### Scenario: Sentence
- **WHEN** the words quoted are not in a table
- **THEN** the line is as before
