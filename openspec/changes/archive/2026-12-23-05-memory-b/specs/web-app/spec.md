# web-app

## ADDED Requirements

### Requirement: The page saves by itself
The server SHALL save the open Conversation after each finished Run, before the page shows its end. When it cannot, the page SHALL say so until a later save succeeds, and the Conversation SHALL go on. A request that ended without a Run SHALL NOT be saved.

#### Scenario: Found again after the server
- **GIVEN** a Conversation of two requests, one with a sent message, and the server ended
- **WHEN** the server starts again and the person chooses the Conversation in the menu
- **THEN** the page shows its requests, steps, message outcomes and answers as before

#### Scenario: Stopped Run found again
- **GIVEN** a saved Conversation with a Run stopped by a limit of 1 Turn
- **WHEN** it is opened by a server with other limits
- **THEN** the page still names the limit of 1 Turn

#### Scenario: Save that fails in the page
- **GIVEN** a file that cannot be written
- **WHEN** a Run ends
- **THEN** the answer is shown with a notice that the Conversation is not saved

### Requirement: Saved Conversations in the menu
The menu SHALL list, under `Conversazioni`, the open Conversation first and then the other saved ones of the Owner, the latest saved first, at most 50, each by its first request on one line; with none, it SHALL say `Nessuna conversazione salvata: la prima comincia scrivendo a IRIS.` Choosing one SHALL open it, on the terms of a new Conversation for the one left, and the next request SHALL go on from it.

#### Scenario: Going on with a saved one (AC8)
- **GIVEN** a saved Conversation and a new one open
- **WHEN** the person chooses the saved one and sends a request
- **THEN** the request to the model holds the messages of the saved one and none of the other's

#### Scenario: Records of the one taken up again
- **GIVEN** a saved Conversation that wrote a note
- **WHEN** it is opened again
- **THEN** `Archivio` lists the note as of this Conversation, and choosing it leads to its request

#### Scenario: Saved one that is no longer there
- **WHEN** the person chooses one that cannot be found or read
- **THEN** a notice says so and the open one stays

#### Scenario: Saved one chosen during a Run
- **GIVEN** a Run in progress
- **WHEN** the person chooses a saved Conversation
- **THEN** the same confirmation as for a new one is asked, and `Annulla` changes nothing

## MODIFIED Requirements

### Requirement: New Conversation
The page SHALL let the person start a new Conversation, at once when nothing is lost by leaving the open one. During a Run, or when the open one could not be saved, it SHALL ask first, saying what is lost and, while a call waits, that its message will not be sent. The new one SHALL start with no messages and an empty Archive. It SHALL be possible during a Run: a Pending call is denied, a late answer of the model is discarded with no action, and the old Run sends no further request.

#### Scenario: Start again
- **GIVEN** a Conversation with a saved note
- **WHEN** the person chooses a new Conversation
- **THEN** no confirmation is asked, every page shows no messages, `Archivio` still lists the note, and the next request's Context holds nothing of the earlier ones but the Profile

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
- **GIVEN** a Run in progress
- **WHEN** the person chooses a new Conversation and then `Annulla`
- **THEN** nothing changes

#### Scenario: Leaving one that could not be saved
- **GIVEN** an answer whose Conversation could not be saved
- **WHEN** the person chooses a new Conversation
- **THEN** the confirmation says that its messages will be lost

### Requirement: The server holds the Conversation
The Conversation SHALL live in the server from its start to its end, and the page only show it. Reloading the page or opening another SHALL show the same Conversation, and closing every page SHALL NOT stop a Run. Once the server ends, what remains of it is what was saved, the memory and the store of the Owner.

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

### Requirement: Records in the page
`Archivio` SHALL list the reminders, with their date in Italian, and the notes the Conversation produced, and under `Non salvati` each one that failed and was not followed by a successful call of the same Tool in the same request. Those kept from other Conversations SHALL be listed under `Prima di questa conversazione`, the initial content of the store never. It SHALL say that they are kept on this computer. An item of the Conversation leads to its request, an earlier one nowhere.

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
