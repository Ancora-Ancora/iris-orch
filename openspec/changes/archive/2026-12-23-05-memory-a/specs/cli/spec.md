## ADDED Requirements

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
`python -m iris.demo_memoria` SHALL show the memory with a simulated model, without credentials nor network, on a new file whose path it prints: by default three Conversations (what is written, the Profile already there, a Memory found with `recall`), with `selettiva` what a limit saves over 40 Memories, with `utenti` two Owners who do not see each other. An unknown scenario SHALL exit with code 2.

#### Scenario: Three Conversations
- **WHEN** the demo runs
- **THEN** the second Conversation uses the Profile with no Tool, the third calls `recall`, and the file printed can be read with a SQLite client

#### Scenario: Two Owners in the demo
- **WHEN** the demo runs with `utenti`
- **THEN** it shows that B finds nothing of A's and that A's Profile is refused to B

## MODIFIED Requirements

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
A line that starts with `!` SHALL be sent without it and its message SHALL be Protected for the whole Conversation; the chat confirms it. `/context` SHALL show the measures of the Conversation, `/memory` the Profile and the latest 10 Memories, and `/exit` SHALL end it. Any other line made only of `/` and one word SHALL be reported as an unknown command and not sent.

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
