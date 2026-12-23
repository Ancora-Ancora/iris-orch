## MODIFIED Requirements

### Requirement: What came of the Conversation
Beside the Conversation the page SHALL list the notes, the reminders and the messages it produced, and what was not done: each message put to the person and not sent, also when a later one of the same request is sent; each other denied call; and each other failed one not followed by a successful call of the same Tool in the same request. It SHALL say that the data is simulated and not kept. Choosing an item SHALL lead to its request.

#### Scenario: Note and reminder listed
- **GIVEN** a Conversation that saved a note and set a reminder
- **WHEN** the person looks at the column
- **THEN** it lists the note's text and the reminder with its date in Italian, and neither notes nor reminders that were in the Mock store before

#### Scenario: Failure put right
- **GIVEN** a request in which a reminder failed and was then set
- **WHEN** the person looks at the column
- **THEN** the reminder is listed and the failure is not

#### Scenario: Message failed, another one sent
- **GIVEN** a request in which a message to Marta was approved and failed, and then one to Luca was approved and sent
- **WHEN** the person looks at the column
- **THEN** it lists the message to Luca among the messages and the one to Marta among what was not done

#### Scenario: From an item to its request
- **WHEN** the person chooses a note in the column
- **THEN** the request that saved it is in view and marked

### Requirement: Critical calls in the page
Every critical call of a Run started from the page SHALL become a Pending call, asked in the thread under its request: `Invio questo messaggio?`, the recipient's full name, channel and address, the whole text, `Invia a <nome>` and `Non inviare`. The Run SHALL wait for the decision. The column SHALL show `Aspetta te` with the message on top while it waits, leading to the question. Every page open on the Conversation SHALL show the same question.

#### Scenario: Message prepared and not sent
- **WHEN** the person asks to write to Marta that they arrive at 8
- **THEN** no message enters the Outbox yet
- **AND** the page shows `Invio questo messaggio?`, `Marta Rossi`, `telegram`, `@marta_rossi`, the text, `Invia a Marta` and `Non inviare`, and the column shows `Aspetta te`

#### Scenario: Rest of the request
- **GIVEN** a request that leads to a note and then a message, in one Turn
- **WHEN** the message waits for the decision
- **THEN** the note is already saved and its step is shown above the question

#### Scenario: From the column to the question
- **GIVEN** a Pending call out of view
- **WHEN** the person chooses `Aspetta te` in the column
- **THEN** the question is in view

### Requirement: One request at a time
While a Run is in progress the server SHALL refuse another request, from whatever page it comes, without queueing it. The page SHALL keep the text the person wrote. While a call waits, the box for a new request SHALL say `Prima decidi sul messaggio in attesa`.

#### Scenario: Second request while working
- **GIVEN** a Run in progress
- **WHEN** another page sends a request
- **THEN** it is refused, no Run starts for it and its text is still in the box

#### Scenario: Request while a call waits
- **GIVEN** a Pending call
- **WHEN** the person looks at the box for a new request
- **THEN** it says `Prima decidi sul messaggio in attesa` and nothing can be sent from it

### Requirement: Progress of a Run in the page
While a Run is in progress the page SHALL say that IRIS is working and show each step within about two seconds from the moment its outcome is known, also before its Turn ends. A step SHALL be shown only once its outcome is known.

#### Scenario: Steps as they end
- **GIVEN** a Run whose first Turn searched and whose second is waiting for the model
- **WHEN** the person looks at the page
- **THEN** it shows the search with its outcome and says that IRIS is working

#### Scenario: Step before the end of its Turn
- **GIVEN** a Turn that saved a note and is waiting for a decision on a message
- **WHEN** the person looks at the page
- **THEN** it shows the step of the note

### Requirement: New Conversation
The page SHALL let the person start a new Conversation, after a confirmation that says what is lost, and, while a call waits, that its message will not be sent. The new one SHALL start with no messages, its own Mock store in the initial state and its own Archive. It SHALL be possible while a Run is in progress: the page starts again at once, a Pending call is denied, what the model answers later is discarded with no action taken, and no further request is sent for the old Run.

#### Scenario: Start again
- **GIVEN** a Conversation with a saved note
- **WHEN** the person confirms a new Conversation
- **THEN** every page shows no messages and no notes, and the next request's Context holds nothing of the earlier ones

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

### Requirement: Only from its own page
The server SHALL accept an action, an answer to a Pending call included, only when the browser declares that it comes from the page itself; without that declaration it SHALL refuse. No site SHALL be able to show the page inside its own.

#### Scenario: Another site
- **GIVEN** a page of another site open in the same browser
- **WHEN** it sends a request or starts a new Conversation
- **THEN** the action is refused and nothing changes

#### Scenario: Another site approves
- **GIVEN** a Pending call and a page of another site open in the same browser
- **WHEN** that page sends a yes for it
- **THEN** the answer is refused, no message is sent and the call still waits

#### Scenario: Origin not declared
- **WHEN** an action arrives with no declared origin
- **THEN** it is refused

#### Scenario: Page framed
- **WHEN** another site puts the page in a frame
- **THEN** the server's answer forbids the browser to show it

## ADDED Requirements

### Requirement: A Pending call waits for the person
A Pending call SHALL wait with no limit of time and SHALL end only by the person's answer, a new Conversation or the end of the server; the last two are denials. Closing or reloading a page SHALL NOT end it: a page opened later SHALL show it again.

#### Scenario: Page reloaded while a call waits (ADR-0008)
- **GIVEN** a Pending call
- **WHEN** every page is closed and one is opened again later
- **THEN** it shows the same question and nothing was sent

#### Scenario: Server ended while a call waits
- **GIVEN** a Pending call
- **WHEN** the person presses Ctrl-C
- **THEN** no message enters the Outbox, the command ends with exit code 0 and no further request is sent to the model

### Requirement: Answering a Pending call
Each answer SHALL name the Conversation and the number the server gave the question. The first answer SHALL decide; an answer to a question no longer open, already decided or of another Conversation SHALL be refused and change nothing, and the page that sent it SHALL show the real outcome.

#### Scenario: Two pages answer
- **GIVEN** a Pending call shown in two pages
- **WHEN** the first chooses `Non inviare` and then the second chooses `Invia a Marta`
- **THEN** the second answer is refused, no message is sent and both pages show `Messaggio non inviato`

#### Scenario: Yes after a new Conversation
- **GIVEN** a page left behind on a Pending call, and a new Conversation started from another page
- **WHEN** the first page chooses `Invia a Marta`
- **THEN** the answer is refused and no message enters the Outbox
- **AND** that page says that nothing was sent with that answer because its Conversation had already ended, and shows the one open now

### Requirement: Time to see a message before answering it
A message that has just appeared, or that the sheet of the column or the confirmation of a new Conversation has just stopped covering, SHALL NOT be answered for about one second. Meanwhile both answers SHALL look disabled; then they SHALL be available with no action of the person.

#### Scenario: Double click on a yes
- **GIVEN** a Turn that asks for a message to Marta and then one to Luca
- **WHEN** the person double clicks `Invia a Marta` and the message to Luca appears under the pointer
- **THEN** only the message to Marta is approved, and the one to Luca still waits

#### Scenario: Double tap on what covers the message
- **GIVEN** a Pending call on a phone, covered by the sheet or by the confirmation
- **WHEN** the person taps twice an item of the sheet, or `Annulla`, and the answers come under the finger
- **THEN** the message is neither sent nor denied, and still waits

#### Scenario: Answers available again
- **GIVEN** a message whose answers are held
- **WHEN** about one second has passed
- **THEN** `Invia a <nome>` and `Non inviare` look active again and can be chosen

### Requirement: Message being sent
After a yes, until the outcome of the sending is known, the page SHALL show `Invio in corso` in place of the question, with the recipient and the text and no buttons.

#### Scenario: Outcome not known yet
- **GIVEN** a Pending call the person has just approved
- **WHEN** the sending has not ended
- **THEN** the page shows `Invio in corso` with the recipient and the text, and neither `Invia a Marta` nor `Non inviare`

### Requirement: Outcome of a message in the page
Once decided, the question SHALL give way to its outcome under the request, above the model's answer, with the recipient and the text: `Messaggio inviato`; `Messaggio non inviato` with `Hai scelto di non inviarlo.`; or, approved and then failed, `Messaggio non inviato` with `L'invio non è riuscito.` and the cause under `Dettagli`. The name shown SHALL be the Contact's. The column SHALL list the message sent, or among what was not done.

#### Scenario: Message sent
- **GIVEN** a Pending call for a message to `marta`
- **WHEN** the person chooses `Invia a Marta`
- **THEN** the page shows `Messaggio inviato` with `Marta Rossi` and the text, then the model's answer, and the column lists the message

#### Scenario: Message not sent by choice
- **WHEN** the person chooses `Non inviare`
- **THEN** the page shows `Messaggio non inviato` and `Hai scelto di non inviarlo.`, and the column lists it among what was not done

#### Scenario: Approved and failed
- **GIVEN** a message approved whose sending then fails
- **WHEN** the Run goes on
- **THEN** the page shows `Messaggio non inviato` and `L'invio non è riuscito.` with the cause under `Dettagli`

### Requirement: Several critical calls in one Turn
Critical calls proposed in the same Turn SHALL be asked one at a time, in order, the next shown once the previous is decided. Each decision SHALL bind only its own call.

#### Scenario: Two messages
- **GIVEN** a Turn that asks for a message to Marta and then one to Luca
- **WHEN** the person sends the first and denies the second
- **THEN** only the message to Marta enters the Outbox, and only one question was shown at a time

### Requirement: Waiting outside the time limit
The time a Pending call waits SHALL NOT count towards the time limit of its Run; the token and Turn limits are unchanged.

#### Scenario: Long decision
- **GIVEN** a time limit of 60 seconds and a Pending call decided after 5 simulated minutes
- **WHEN** the person approves and the model answers at once
- **THEN** the Run stops as completed and the message is sent

### Requirement: Telling that IRIS waits
While a call waits, the title of the page SHALL be `Aspetta te · IRIS`, and assistive technology SHALL be told once `Messaggio a <nome>: aspetta la tua decisione`. The focus SHALL NOT move by itself, and no notification nor sound SHALL be used.

#### Scenario: Title while waiting
- **GIVEN** a page open in a tab the person is not looking at
- **WHEN** a call starts to wait
- **THEN** the tab's title is `Aspetta te · IRIS`, and once decided it goes back to `IRIS`

#### Scenario: Writing while a call starts to wait
- **GIVEN** the person writing in the box
- **WHEN** a call starts to wait
- **THEN** the text and the cursor stay where they were, only sending is held back, and the announcement is made once
