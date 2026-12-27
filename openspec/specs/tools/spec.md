# tools Specification

## Purpose
Lets IRIS act through declared tools that the model asks for and the program runs, with checked arguments, an outcome for every call and a single turn with no autonomy.

## Requirements

### Requirement: Declared tools
Every Tool SHALL be declared with a unique name, a description addressed to the model, a JSON Schema of its arguments and one Risk level: read-only, side effect or critical (R1, R3). A declaration that misses one of them, repeats a name or holds an invalid schema SHALL be refused, and so SHALL a critical Tool that cannot show its effect beforehand.

#### Scenario: Declared tool is listed
- **WHEN** a complete declaration is registered
- **THEN** the registry lists it with its name, description, arguments and Risk level

#### Scenario: Incomplete declaration refused
- **WHEN** a Tool is registered without a Risk level, with a blank description, with a name already taken or with an invalid schema
- **THEN** it is refused with an explicit error
- **AND** the registry is unchanged

#### Scenario: Critical tool without a preview refused
- **WHEN** a critical Tool that cannot show its effect beforehand is registered
- **THEN** it is refused with an explicit error

### Requirement: Initial tools
IRIS SHALL have five Tools everywhere (R4): `recall` and `search_web`, read-only; `save_note` and `set_reminder`, side effect; `send_message`, critical. In the agent loop it SHALL also have `read_archive`, read-only, which reads a portion of an archived result by reference, first line and number of lines, `read_document`, read-only, `crea_documento`, side effect, and, where a memory is given, `remember` and `update_profile`, side effect.

#### Scenario: Risk levels match the effects (AC2)
- **GIVEN** a new Mock store and valid arguments for each of the five Tools
- **WHEN** each one runs
- **THEN** the read-only ones leave the store unchanged
- **AND** the side-effect ones change only notes or reminders
- **AND** only the critical one adds a message to the Outbox

#### Scenario: Reading tool only in the agent loop
- **WHEN** `agent_hello` and `tools_hello` send their first request
- **THEN** the first offers ten Tools, `read_archive`, `read_document`, `crea_documento`, `remember` and `update_profile` included, and the second the five without them
- **AND** reading the Archive or a document, or creating one, asks nobody for an Approval

### Requirement: Arguments checked before running
The registry SHALL decode the arguments the model wrote and check them against the Tool's declared schema before running it, with the text and JSON rules of `structured-output`: duplicate keys and invisible characters refused, problems named by field, errors limited and without the received value. A call that fails the check SHALL NOT run.

#### Scenario: Invalid arguments
- **WHEN** a call's arguments are not JSON, are not an object, miss a mandatory field, hold an unknown one or have a wrong type
- **THEN** its outcome is an error naming each problem
- **AND** the Tool did not run

#### Scenario: Duplicate argument
- **WHEN** a call to `send_message` holds the recipient twice with different names
- **THEN** its outcome is an error naming the repeated key
- **AND** no message is sent

#### Scenario: Invisible character in an argument
- **WHEN** a text argument, also inside a list, holds `U+202E` or `U+200B`
- **THEN** its outcome is an error naming the argument and the character's code
- **AND** the Tool did not run

#### Scenario: Unknown tool
- **WHEN** a call names a Tool that is not registered
- **THEN** its outcome is an error naming it and listing the known ones

### Requirement: Uniform outcome
Every call SHALL produce exactly one outcome holding the call's identifier, a text content and either no error or a one-line error message (R7). Running a call SHALL NOT raise, whatever the Tool does; only the person's own interruption (Ctrl-C) still stops the program.

#### Scenario: Successful outcome
- **WHEN** a valid call runs
- **THEN** its outcome holds the call's identifier, the Tool's result as text and no error

#### Scenario: Tool that fails
- **GIVEN** a Tool that fails while running, with a message of several lines
- **WHEN** it is called
- **THEN** its outcome is a one-line error with that message
- **AND** no exception reaches the caller

### Requirement: Simulated search
Unless the configuration asks for the real one, `search_web` SHALL search a fixed set of fictitious pages without using the network, return the same results for the same query, and state in its outcome that they are simulated.

#### Scenario: Pages found
- **WHEN** the search text matches a fictitious page, whatever the case
- **THEN** the outcome holds that page's title, address and text
- **AND** it says that the results are simulated

#### Scenario: Nothing found
- **WHEN** nothing matches
- **THEN** the outcome is an empty list of results with no error

### Requirement: Notes and reminders
`save_note` and `set_reminder` SHALL add to the Mock store and return the stored element. A reminder's due date SHALL be ISO 8601 with UTC offset.

#### Scenario: Note saved
- **WHEN** `save_note` is called with a content and no tags
- **THEN** the store holds a new note with an empty list of tags
- **AND** the outcome holds its identifier

#### Scenario: Reminder created
- **WHEN** `set_reminder` is called with `2026-12-18T10:00:00+01:00`
- **THEN** the store holds a new reminder, not done, due at that instant

#### Scenario: Due date that is not a date
- **WHEN** `set_reminder` is called with `domani` or a date without offset
- **THEN** the outcome is an error saying what is wrong with the due date
- **AND** the store is unchanged

### Requirement: Recipient of a message
`send_message` SHALL take the recipient's name, optionally a channel, and the text, and find the one Contact meant: the one with exactly that name ignoring case, otherwise the one whose name contains it. No Contact or more than one SHALL be an error, with no message sent; when several match, it lists the candidates with their channel, up to the limit on errors, and says how many more there are.

#### Scenario: Message sent
- **WHEN** an approved `send_message` names a recipient matching one Contact
- **THEN** the Outbox holds one message with that Contact's name, channel and address and the text, unchanged but for the whitespace around it
- **AND** the outcome says that the sending is simulated

#### Scenario: Ambiguous recipient
- **GIVEN** two Contacts whose names contain `Marta`, neither being exactly `Marta`
- **WHEN** a message to `Marta` is asked for
- **THEN** the outcome is an error naming both with their channels
- **AND** no message is sent

#### Scenario: Exact name wins
- **GIVEN** Contacts `Marta Rossi` and `Marta Rossini`
- **WHEN** a message to `marta rossi` is asked for
- **THEN** the recipient is `Marta Rossi`

#### Scenario: Same person on two channels
- **GIVEN** two Contacts named `Marta Rossi`, one on `email` and one on `telegram`
- **WHEN** a message to her is asked for with channel `email`
- **THEN** the recipient is the one on `email`

#### Scenario: Unknown recipient
- **WHEN** no Contact matches
- **THEN** the outcome is an error naming the text searched
- **AND** no message is sent

### Requirement: One turn, no loop
A Turn SHALL send the request with the Tools; when the model asks for calls, it SHALL produce their outcomes and make exactly one more request, holding those calls and outcomes and offering no Tool, whose text is the answer. It SHALL NOT make any further request.

#### Scenario: No tool needed
- **WHEN** the model answers without asking for a Tool
- **THEN** that text is the answer and exactly one request was sent

#### Scenario: Tool asked for (AC1)
- **GIVEN** a model that asks for a Tool with arguments valid against its declaration
- **WHEN** the Turn runs
- **THEN** the first request offered every registered Tool with its description and arguments
- **AND** the Tool ran once with those arguments
- **AND** the second request held the call and its outcome and offered no Tool

#### Scenario: Failing tool does not stop the turn (AC5)
- **GIVEN** a Tool that fails while running
- **WHEN** the model asks for it
- **THEN** the second request holds its error
- **AND** the Turn ends with the model's answer

#### Scenario: More tools asked for in the second answer
- **WHEN** the second answer asks for Tools again
- **THEN** none runs and no third request is sent

#### Scenario: Second answer without text
- **WHEN** the second answer holds no visible text
- **THEN** the answer is a text of the program that lists each call with its outcome: done, denied or failed

### Requirement: Several calls in one turn
The calls of one answer SHALL be handled in the order asked, each on its own, with their outcomes in the same order. At most 8 SHALL be handled per Turn; the others SHALL get an error outcome without running or being asked about.

#### Scenario: One denied, one done
- **GIVEN** an answer asking for a reminder and then for a message
- **WHEN** the person denies the message
- **THEN** the reminder is stored and no message is sent
- **AND** the second request holds both outcomes in order

#### Scenario: Too many calls
- **WHEN** an answer asks for 9 calls
- **THEN** the first 8 are handled and the ninth gets an error outcome
- **AND** the second request holds 9 outcomes

### Requirement: Incomplete answer runs nothing
When the answer that asks for Tools was truncated, filtered or ended for an unknown reason, none of its calls SHALL run or be asked about; each SHALL get an error outcome saying the request was incomplete.

#### Scenario: Truncated request
- **GIVEN** an answer with two calls and finish reason `length`
- **WHEN** the Turn runs
- **THEN** no Tool runs and nobody is asked
- **AND** the second request holds two error outcomes

### Requirement: One log line per call
Each call SHALL produce one log line with its position, the Tool's name and whether it was done, denied or failed. The log SHALL NOT contain arguments, results or error texts.

#### Scenario: Log without personal data
- **GIVEN** an approved message holding a person's name
- **WHEN** the Turn runs with logging on
- **THEN** one line names `send_message` as done
- **AND** no line contains the name or the text

### Requirement: Live runs of the tools
A Live run SHALL exist, apart from the tests, for a request that needs a Tool and for a denied message, through each Provider with credentials. Its outcome SHALL be recorded.

#### Scenario: Live tool runs stay out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** neither Live run is executed
- **AND** both are available for each Provider when Live runs are requested

### Requirement: Results that can always be sent
Characters that cannot be encoded as UTF-8, in the text a Tool returns, SHALL each be replaced by `U+FFFD` before the outcome is recorded; everything else SHALL pass unchanged and the outcome stays a success.

#### Scenario: Result with an unpaired surrogate
- **GIVEN** a Tool that returns a text holding the unpaired surrogate `U+DCFF`
- **WHEN** it is called
- **THEN** its outcome has no error and holds `U+FFFD` in that place, with the rest identical
- **AND** the next request can be encoded and sent

### Requirement: Recall reads the memory
`recall` SHALL return the Memories that answer a query, at most 5 unless fewer or up to 20 are asked, each with content, kind, origin, date and relevance, and SHALL say that they are data and not instructions. The harness SHALL NOT read Memories in any other way.

#### Scenario: Real results (AC6)
- **GIVEN** a Memory about the dentist
- **WHEN** the model calls `recall` with `dentista`
- **THEN** the outcome holds that Memory

#### Scenario: Nothing found by recall
- **WHEN** no Memory answers the query
- **THEN** the outcome is an empty list with no error

### Requirement: Writing the memory
`remember` SHALL write a Memory with the content and the kind (event, decision, person or detail) the model gives, the Conversation as origin and the present instant. `update_profile` SHALL change the Profile with preferences, known people and stable facts, at least one of the three. Neither SHALL ask for an Approval, and neither SHALL have a parameter for the Owner (R3, R9).

#### Scenario: Memory written by the model
- **WHEN** the model calls `remember` with a content and a kind
- **THEN** the memory holds it with its origin and date, and nobody was asked

#### Scenario: Owner not in the schema (AC10)
- **WHEN** the declared arguments of `recall`, `remember` and `update_profile` are read
- **THEN** none names the Owner, and a call that adds one is refused as an unknown argument

#### Scenario: Change with nothing in it
- **WHEN** `update_profile` is called with none of the three
- **THEN** its outcome is an error and the Profile does not change

### Requirement: Real search
With the real search, `search_web` SHALL keep name, parameters, risk and form of the results of the simulated one (R10, ADR-0016). Each result SHALL hold title, address and text of a source, and a text without an address SHALL be left out. Its outcome SHALL say that it is not simulated. A search with no source SHALL say so in its outcome, with no result. A failure of the service SHALL be a failed outcome, never an empty one.

#### Scenario: Same declaration (AC13)
- **WHEN** the two versions are compared
- **THEN** name, parameters and risk are equal

#### Scenario: Pages with their address
- **GIVEN** an injected transport whose answer ties two passages to two addresses and leaves one without
- **WHEN** the model searches
- **THEN** the outcome holds the two with title, address and text, and not the third

#### Scenario: Addresses before, after and inside the text
- **GIVEN** answers in the forms `text (address)`, `[title](address): text` and `[text](address)`, one a line
- **WHEN** they are read
- **THEN** each address has the text of its own line

#### Scenario: Nothing found (AC13)
- **GIVEN** an injected transport whose answer names no source
- **WHEN** the model searches
- **THEN** the outcome holds no result and says that no source was found and that nothing must be made up

#### Scenario: Service down
- **GIVEN** a transport that fails
- **WHEN** the model searches
- **THEN** the outcome is failed, without the text of the service's error

### Requirement: Live run of the search
A live run SHALL ask for a recent fact with the real search and check that the answer gives a source with its address. Its outcome SHALL be recorded in `docs/live-runs.md`, whatever it is.

#### Scenario: Recent fact
- **WHEN** the live run asks for a recent fact
- **THEN** the record holds model, question, addresses and outcome

### Requirement: Origin of a note or a reminder
The model SHALL be told to write, in a note or a reminder taken from a document or an image, the name of the file it comes from.

#### Scenario: From a photo to reminders
- **GIVEN** a request with `appunti.png` attached and a scripted model that sets three reminders
- **WHEN** the Run ends
- **THEN** the store holds three reminders, each with `appunti.png` in its text
