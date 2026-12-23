## ADDED Requirements

### Requirement: Memory in the page
`Memoria` SHALL show what IRIS knows of the person: the Profile, with preferences, known people and stable facts, and the latest 50 Memories, newest first, each with its kind and its date in Italian. It SHALL be read only, be brought up to date while IRIS works, and say when there is nothing yet or when the memory cannot be read. A step that writes or searches the memory SHALL be told in Italian in its request.

#### Scenario: What IRIS knows
- **GIVEN** a Profile with the city Valencia and a Memory about the pool
- **WHEN** the person opens `Memoria`
- **THEN** both are there, the Memory with its date in Italian

#### Scenario: Written while the page is open
- **GIVEN** the page on `Memoria`
- **WHEN** IRIS changes the Profile
- **THEN** the change appears without any action of the person

#### Scenario: Nothing known yet
- **WHEN** Profile and Memories are empty
- **THEN** it says that what IRIS remembers will be there

## MODIFIED Requirements

### Requirement: The server holds the Conversation
The Conversation SHALL live in the server from its start to its end, and the page only show it. Reloading the page or opening another SHALL show the same Conversation, and closing every page SHALL NOT stop a Run. Its messages SHALL NOT be kept once the server ends; the memory and the store of the Owner are.

#### Scenario: Page reloaded during a Run
- **GIVEN** a Run with one Turn done
- **WHEN** the page is reloaded
- **THEN** it shows the request and its step, and later the answer

#### Scenario: Two pages
- **GIVEN** two pages open on the Conversation
- **WHEN** the person sends a request from one
- **THEN** the other shows the request and then the answer without being reloaded

#### Scenario: No page open
- **GIVEN** a request sent from a page that is then closed
- **WHEN** the page is opened again after the Run ended
- **THEN** the answer is there

### Requirement: New Conversation
The page SHALL let the person start a new Conversation, after a confirmation that says that its messages are lost, while notes, reminders and memory stay, and, while a call waits, that its message will not be sent. The new one SHALL start with no messages and its own Archive, on the same store and memory. It SHALL be possible while a Run is in progress: the page starts again at once, a Pending call is denied, what the model answers later is discarded with no action taken, and no further request is sent for the old Run.

#### Scenario: Start again
- **GIVEN** a Conversation with a saved note
- **WHEN** the person confirms a new Conversation
- **THEN** every page shows no messages, `Archivio` still lists the note, and the next request's Context holds nothing of the earlier ones but the Profile

#### Scenario: Start again while IRIS works
- **GIVEN** a Run waiting for the model, whose answer will ask for a note
- **WHEN** the person confirms a new Conversation and then the model answers
- **THEN** a new request can be sent before that answer comes
- **AND** the note is not saved, no request follows for the old Run and the page does not change

#### Scenario: Start again while a call waits
- **GIVEN** a Pending call for a message to Marta Rossi
- **WHEN** the person chooses a new Conversation
- **THEN** the confirmation says `Il messaggio a Marta Rossi in attesa non verrà inviato.`
- **AND** once confirmed, no message enters the Outbox and no request follows for the old Run

#### Scenario: Confirmation refused
- **WHEN** the person chooses a new Conversation and then `Annulla`
- **THEN** nothing changes

### Requirement: Entries not yet available
An entry whose feature does not exist yet, and `Allega` in the box, SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Conoscenza`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Conoscenza` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita` and `Memoria` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

#### Scenario: Back to the Conversation
- **GIVEN** a text being written in the box
- **WHEN** the person opens `Posta in uscita` and then goes back with the browser
- **THEN** the Conversation is shown with the text still in the box

#### Scenario: View brought up to date
- **GIVEN** the page on `Archivio` and a Run in progress
- **WHEN** the Run saves a note
- **THEN** the note appears without any action of the person

#### Scenario: Unknown address
- **WHEN** the page is opened at an address that names no view
- **THEN** it shows the Conversation

### Requirement: Outbox in the page
`Posta in uscita` SHALL list the messages sent before this Conversation, under `Prima di questa conversazione`, and those of the Conversation: those sent, and under `Non inviati` each one put to the person and not sent, also when a later one of the same request is sent, and each other one that failed and was not followed by one sent in the same request. It SHALL say that sending is simulated. Choosing a message of the Conversation SHALL lead to its request; an earlier one leads nowhere.

#### Scenario: Message failed, another one sent
- **GIVEN** a request in which a message to Marta was approved and failed, and then one to Luca was approved and sent
- **WHEN** the person opens `Posta in uscita`
- **THEN** it lists the message to Luca among those sent and the one to Marta under `Non inviati`

#### Scenario: No messages
- **WHEN** the person opens it before any message
- **THEN** it says that the messages of this Conversation will be there

### Requirement: Records in the page
`Archivio` SHALL list the reminders, with their date in Italian, and the notes the Conversation produced, and under `Non salvati` each one that failed and was not followed by a successful call of the same Tool in the same request. Those kept from before SHALL be listed under `Prima di questa conversazione`, the initial content of the store never. It SHALL say that they are kept on this computer. Choosing an item of the Conversation SHALL lead to its request; an earlier one leads nowhere.

#### Scenario: Note and reminder listed
- **GIVEN** a Conversation that saved a note and set a reminder
- **WHEN** the person opens `Archivio`
- **THEN** it lists the note's text and the reminder with its date in Italian, and nothing of the initial content of the store

#### Scenario: Failure put right
- **GIVEN** a request in which a reminder failed and was then set
- **WHEN** the person opens `Archivio`
- **THEN** the reminder is listed and the failure is not

#### Scenario: From an item to its request
- **WHEN** the person chooses a note
- **THEN** the Conversation is shown with the request that saved it in view and marked

#### Scenario: Note of an earlier Conversation
- **GIVEN** a note saved before the server was started again
- **WHEN** the person opens `Archivio`
- **THEN** the note is under `Prima di questa conversazione` and cannot be chosen
