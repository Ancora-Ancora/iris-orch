# cli

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Options of the chat
The chat SHALL accept `--model`, `--identity`, `--nega`, `--verbose`, `--max-turns`, `--max-seconds` and `--max-tokens` as `agent_hello` does, `--budget` over `IRIS_CONTEXT_MAX_TOKENS`, and `--resume` with the name of a saved Conversation. With `--verbose` it SHALL print the measures after every answer. It SHALL have no option that approves.

#### Scenario: Tight budget
- **GIVEN** a scripted provider and `--budget 2400`
- **WHEN** the person writes enough messages to pass the share
- **THEN** a compaction happens and every request stays within 2400 tokens

#### Scenario: Measures after every answer
- **WHEN** the chat runs with `--verbose`
- **THEN** each answer is followed on standard error by the measures so far, and without it they appear only with `/context`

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
