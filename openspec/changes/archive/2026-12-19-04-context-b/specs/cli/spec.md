# Spec Delta

## ADDED Requirements

### Requirement: Chat with IRIS
`python -m iris.chat` SHALL hold one Conversation at the terminal: each line the person writes is a request pursued by its own Run, with its own limits and its own date, on one Mock store and one Archive. Only the answers go to standard output; the lines of each Turn, and the Stop reason when it is not completed, go to standard error. A blank line is ignored, and a Run that stops as error does not end the chat.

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
A line that starts with `!` SHALL be sent without it and its message SHALL be Protected for the whole Conversation; the chat confirms it. `/context` SHALL show the measures of the Conversation and `/exit` SHALL end it. Any other line made only of `/` and one word SHALL be reported as an unknown command and not sent.

#### Scenario: Protected message
- **WHEN** the person writes `!Rispondi sempre con una frase.`
- **THEN** the model receives `Rispondi sempre con una frase.` and the message survives a later compaction identical

#### Scenario: Measures on request
- **WHEN** the person writes `/context` after two answers
- **THEN** requests, peak, total, compactions, Restarts and the tokens of the summaries are shown, and no request is sent

#### Scenario: Unknown command
- **WHEN** the person writes `/aiuto`
- **THEN** a line says that the command is unknown, names the known ones, and no request is sent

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
The chat SHALL accept `--model`, `--identity`, `--nega`, `--verbose`, `--max-turns`, `--max-seconds` and `--max-tokens` as `agent_hello` does, and `--budget` over `IRIS_CONTEXT_MAX_TOKENS`. With `--verbose` it SHALL print the measures after every answer. It SHALL have no option that approves.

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

## MODIFIED Requirements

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
