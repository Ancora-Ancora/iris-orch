# Delta for web-app

## ADDED Requirements

### Requirement: Menu of the page
The page SHALL have a menu with these entries, in order: `Nuova conversazione`, `In attesa`; under `Lavoro` `Attività`, `Pianificazioni`, `Webhook`; under `Dati` `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`; under `Controllo` `Esecuzioni`, `Sicurezza`, `Valutazioni`, `Laboratorio`; at the end `Operatore`, `Impostazioni`, `Tema`, `Esci`. It SHALL say that Conversations are not saved yet. On a wide screen the person can close it and open it again.

#### Scenario: Menu closed and opened
- **GIVEN** a window 1440 pixels wide
- **WHEN** the person closes the menu
- **THEN** the view takes its place, and a button at the top opens the menu again

#### Scenario: View being shown
- **WHEN** the person chooses `Archivio`
- **THEN** that entry is marked as the current one, also for assistive technology

### Requirement: Open Conversation in the menu
When the open Conversation has requests, the menu SHALL show it after the other groups, by its first request on one line, and choosing it SHALL show the Conversation.

#### Scenario: Back from another view
- **GIVEN** a Conversation whose first request is `Ricordami di chiamare il dentista`, and the page on `Archivio`
- **WHEN** the person chooses `Ricordami di chiamare il dentista` in the menu
- **THEN** the Conversation is shown

#### Scenario: Empty Conversation in the menu
- **WHEN** the open Conversation has no requests
- **THEN** the menu shows no entry for it

### Requirement: Entries not yet available
An entry whose feature does not exist yet, and `Allega` in the box, SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Memoria`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Memoria` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio` and `Posta in uscita` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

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

### Requirement: Calls waiting for the person
`In attesa` SHALL list the Pending call with its recipient, or say that nothing waits. Choosing it SHALL lead to the question in the thread, the only place where it is answered. While a call waits, the menu SHALL show how many beside `In attesa`, and the button that opens the menu, when shown, SHALL be marked.

#### Scenario: Nothing waits
- **WHEN** the person opens `In attesa` with no Pending call
- **THEN** it says `Niente ti aspetta` and the menu shows no number

#### Scenario: Menu closed while a call waits
- **GIVEN** a window 390 pixels wide, the page on `Archivio` and a call that starts to wait
- **WHEN** the person looks at the top of the page
- **THEN** the button of the menu is marked, and its name for assistive technology says that something waits

### Requirement: Outbox in the page
`Posta in uscita` SHALL list the messages of the Conversation: those sent, and under `Non inviati` each one put to the person and not sent, also when a later one of the same request is sent, and each other one that failed and was not followed by one sent in the same request. It SHALL say that the data is simulated and not kept. Choosing a message SHALL lead to its request.

#### Scenario: Message failed, another one sent
- **GIVEN** a request in which a message to Marta was approved and failed, and then one to Luca was approved and sent
- **WHEN** the person opens `Posta in uscita`
- **THEN** it lists the message to Luca among those sent and the one to Marta under `Non inviati`

#### Scenario: No messages
- **WHEN** the person opens it before any message
- **THEN** it says that the messages of this Conversation will be there

### Requirement: Records in the page
`Archivio` SHALL list the reminders, with their date in Italian, and the notes the Conversation produced, and under `Non salvati` each one that failed and was not followed by a successful call of the same Tool in the same request. What was in the Mock store before SHALL NOT be listed. It SHALL say that the data is simulated and not kept. Choosing an item SHALL lead to its request.

#### Scenario: Note and reminder listed
- **GIVEN** a Conversation that saved a note and set a reminder
- **WHEN** the person opens `Archivio`
- **THEN** it lists the note's text and the reminder with its date in Italian, and neither notes nor reminders that were in the Mock store before

#### Scenario: Failure put right
- **GIVEN** a request in which a reminder failed and was then set
- **WHEN** the person opens `Archivio`
- **THEN** the reminder is listed and the failure is not

#### Scenario: From an item to its request
- **WHEN** the person chooses a note
- **THEN** the Conversation is shown with the request that saved it in view and marked

### Requirement: New Conversation with nothing to lose
When the open Conversation is empty, `Nuova conversazione` SHALL show it with no confirmation, and start no other one.

#### Scenario: Nothing to lose
- **GIVEN** a Conversation with no requests, and the page on `Archivio`
- **WHEN** the person chooses `Nuova conversazione`
- **THEN** the empty Conversation is shown, with no confirmation

### Requirement: Theme
The page SHALL have a light and a dark theme. `Tema` SHALL go from the system's one, the default, to the light, to the dark and back, showing which is chosen. Text SHALL have a contrast of at least 4.5 to 1 in both. The chosen theme SHALL be there from the first drawing of the page.

#### Scenario: Theme of the system
- **GIVEN** a browser that asks for a dark look and no theme chosen
- **WHEN** the page is opened
- **THEN** it is dark and `Tema` says `Sistema`

#### Scenario: Theme chosen
- **GIVEN** the dark theme chosen
- **WHEN** the page is reloaded
- **THEN** it is dark from the start, whatever the system asks for

### Requirement: Kept in the browser
The page SHALL keep in the browser only the theme and whether the menu is closed on a wide screen, never anything of a Conversation. When the browser keeps nothing, the page SHALL work with the defaults.

#### Scenario: What is kept
- **GIVEN** a Conversation with a note and a message sent, and the menu closed
- **WHEN** what the browser keeps for the page is read
- **THEN** it holds the theme and the state of the menu, and no text of the Conversation

#### Scenario: Browser that keeps nothing
- **GIVEN** a browser that refuses to keep data
- **WHEN** the person changes the theme
- **THEN** the theme changes, and the page goes on working

### Requirement: Critical calls asked in the thread
Every critical call of a Run started from the page SHALL become a Pending call, asked in the thread under its request: `Invio questo messaggio?`, the recipient's full name, channel and address, the whole text, `Invia a <nome>` and `Non inviare`. The Run SHALL wait for the decision. While it waits, `In attesa` SHALL list it. Every page open on the Conversation SHALL show the same question.

#### Scenario: Message prepared and not sent
- **WHEN** the person asks to write to Marta that they arrive at 8
- **THEN** no message enters the Outbox yet
- **AND** the page shows `Invio questo messaggio?`, `Marta Rossi`, `telegram`, `@marta_rossi`, the text, `Invia a Marta` and `Non inviare`, and the menu shows `1` beside `In attesa`

#### Scenario: Rest of the request
- **GIVEN** a request that leads to a note and then a message, in one Turn
- **WHEN** the message waits for the decision
- **THEN** the note is already saved and its step is shown above the question

#### Scenario: From the menu to the question
- **GIVEN** a Pending call out of view
- **WHEN** the person opens `In attesa` and chooses the message
- **THEN** the Conversation is shown with the question in view

## MODIFIED Requirements

### Requirement: Summaries and Restarts in the page
When older messages were summarised, or IRIS restarted from a clean Context, the page SHALL say so with one line above the request during which it happened. Every message SHALL stay visible in the page. Failed summaries and the measures of the Context SHALL NOT be shown.

#### Scenario: Summary during a request
- **GIVEN** a Conversation whose fifth request causes a compaction
- **WHEN** it ends
- **THEN** the line about the summary is above the fifth request, and the first four are still shown whole

#### Scenario: Restart during a request
- **WHEN** a Run restarts from a clean Context
- **THEN** the line above its request says that IRIS went on with the essentials and can read the rest again, without the word `archivio`

### Requirement: Narrow screens and keyboard
On a narrow screen the menu SHALL be a drawer over the page, closed at first, opened by a button at the top; choosing an entry, Escape or a tap outside SHALL close it. Nothing SHALL need horizontal scrolling. Every action SHALL be possible with the keyboard alone: Enter sends and Shift with Enter starts a new line.

#### Scenario: Phone width
- **GIVEN** a window 390 pixels wide and a Conversation that saved a note
- **WHEN** the person opens the menu and chooses `Archivio`
- **THEN** the drawer closes and the note is shown, and choosing it shows its request

#### Scenario: Keyboard only
- **WHEN** the person uses only the keyboard
- **THEN** they can send a request, unfold its steps, open each view that works, reach its items, and confirm or cancel a new Conversation

### Requirement: Time to see a message before answering it
A message that has just appeared, or that the menu, another view or the confirmation of a new Conversation has just stopped covering, SHALL NOT be answered for about one second. Meanwhile both answers SHALL look disabled; then they SHALL be available with no action of the person.

#### Scenario: Double click on a yes
- **GIVEN** a Turn that asks for a message to Marta and then one to Luca
- **WHEN** the person double clicks `Invia a Marta` and the message to Luca appears under the pointer
- **THEN** only the message to Marta is approved, and the one to Luca still waits

#### Scenario: Double tap on what covers the message
- **GIVEN** a Pending call on a phone, covered by the menu, by another view or by the confirmation
- **WHEN** the person taps twice outside the menu, an item of `In attesa`, or `Annulla`, and the answers come under the finger
- **THEN** the message is neither sent nor denied, and still waits

#### Scenario: Answers available again
- **GIVEN** a message whose answers are held
- **WHEN** about one second has passed
- **THEN** `Invia a <nome>` and `Non inviare` look active again and can be chosen

### Requirement: Outcome of a message in the page
Once decided, the question SHALL give way to its outcome under the request, above the model's answer, with the recipient and the text: `Messaggio inviato`; `Messaggio non inviato` with `Hai scelto di non inviarlo.`; or, approved and then failed, `Messaggio non inviato` with `L'invio non è riuscito.` and the cause under `Dettagli`. The name shown SHALL be the Contact's. `Posta in uscita` SHALL list it, among those sent or those not sent.

#### Scenario: Message sent
- **GIVEN** a Pending call for a message to `marta`
- **WHEN** the person chooses `Invia a Marta`
- **THEN** the page shows `Messaggio inviato` with `Marta Rossi` and the text, then the model's answer, and `Posta in uscita` lists the message

#### Scenario: Message not sent by choice
- **WHEN** the person chooses `Non inviare`
- **THEN** the page shows `Messaggio non inviato` and `Hai scelto di non inviarlo.`, and `Posta in uscita` lists it among those not sent

#### Scenario: Approved and failed
- **GIVEN** a message approved whose sending then fails
- **WHEN** the Run goes on
- **THEN** the page shows `Messaggio non inviato` and `L'invio non è riuscito.` with the cause under `Dettagli`

## REMOVED Requirements

### Requirement: Critical calls in the page
**Reason**: It named the column, which goes away; everything else of it holds.
**Migration**: `Critical calls asked in the thread` has the same behaviour, with `In attesa` in place of the column.

### Requirement: What came of the Conversation
**Reason**: The column beside the Conversation goes away: the page follows the course's reference screen, whose menu has a page for each kind of thing.
**Migration**: Messages are in `Outbox in the page`, notes and reminders in `Records in the page`, the message waiting in `Calls waiting for the person`; other calls that failed or were denied are told by the steps of their request.
